// lib/blocs/session/session_bloc.dart
// Aspire ERP — Session BLoC
// Manages the global app session: login, logout, token refresh,
// permission loading, and auto-restore from secure storage.

import 'dart:async';
import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import '../../models/user_model.dart';
import '../../config/app_config.dart';
import '../../repositories/auth_repository.dart';

part 'session_event.dart';
part 'session_state.dart';

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  final AuthRepository _authRepository;
  final FlutterSecureStorage _secureStorage;
  final Logger _logger;

  Timer? _tokenRefreshTimer;

  SessionBloc({
    required AuthRepository authRepository,
    required FlutterSecureStorage secureStorage,
    Logger? logger,
  })  : _authRepository = authRepository,
        _secureStorage = secureStorage,
        _logger = logger ?? Logger(),
        super(const SessionInitial()) {
    on<SessionStarted>(_onSessionStarted);
    on<SessionLogin>(_onSessionLogin);
    on<SessionFacultyLogin>(_onSessionFacultyLogin);
    on<SessionLogout>(_onSessionLogout);
    on<SessionRefreshToken>(_onSessionRefreshToken);
    on<SessionPermissionsLoaded>(_onSessionPermissionsLoaded);
    on<SessionPermissionChecked>(_onSessionPermissionChecked);
    on<SessionUserUpdated>(_onSessionUserUpdated);
    on<SessionExpired>(_onSessionExpired);
  }

  // ── App Start: Restore session from secure storage ──────────────
  Future<void> _onSessionStarted(
    SessionStarted event,
    Emitter<SessionState> emit,
  ) async {
    emit(const SessionLoading(message: 'Restoring session…'));
    try {
      final sessionJson = await _secureStorage.read(key: AppConfig.sessionKey);
      if (sessionJson == null) {
        _logger.i('[Session] No stored session found → Unauthenticated');
        emit(const SessionUnauthenticated());
        return;
      }

      final session = SessionModel.fromJson(
        jsonDecode(sessionJson) as Map<String, dynamic>,
      );

      if (session.isExpired) {
        _logger.w('[Session] Stored session expired → attempting refresh');
        if (session.refreshToken != null) {
          add(SessionRefreshToken(refreshToken: session.refreshToken!));
        } else {
          await _clearSession();
          emit(const SessionUnauthenticated());
        }
        return;
      }

      _logger.i('[Session] Session restored for ${session.user.username}');
      _scheduleTokenRefresh(session);
      emit(SessionAuthenticated(session: session));
    } catch (e) {
      _logger.e('[Session] Error restoring session: $e');
      await _clearSession();
      emit(const SessionUnauthenticated());
    }
  }

  // ── Admin Login ──────────────────────────────────────────────────
  Future<void> _onSessionLogin(
    SessionLogin event,
    Emitter<SessionState> emit,
  ) async {
    emit(const SessionLoading(message: 'Signing in…'));
    try {
      final result = await _authRepository.login(
        LoginRequest(
          emailOrUsername: event.emailOrUsername,
          password: event.password,
          rememberMe: event.rememberMe,
          loginType: 'admin',
        ),
      );

      result.fold(
        (failure) {
          _logger.w('[Session] Admin login failed: ${failure.message}');
          emit(SessionError(message: failure.message, code: failure.code));
        },
        (session) async {
          await _persistSession(session);
          _scheduleTokenRefresh(session);
          _logger.i('[Session] Admin login success: ${session.user.username}');
          emit(SessionAuthenticated(session: session));
          // Load full permission set in background
          add(SessionPermissionsLoaded(userId: session.user.id));
        },
      );
    } catch (e) {
      _logger.e('[Session] Login exception: $e');
      emit(SessionError(message: 'An unexpected error occurred. Please try again.'));
    }
  }

  // ── Faculty Login ────────────────────────────────────────────────
  Future<void> _onSessionFacultyLogin(
    SessionFacultyLogin event,
    Emitter<SessionState> emit,
  ) async {
    emit(const SessionLoading(message: 'Signing in as Faculty…'));
    try {
      final result = await _authRepository.login(
        LoginRequest(
          emailOrUsername: event.employeeIdOrEmail,
          password: event.password,
          rememberMe: event.rememberMe,
          loginType: 'faculty',
        ),
      );

      result.fold(
        (failure) {
          _logger.w('[Session] Faculty login failed: ${failure.message}');
          emit(SessionError(message: failure.message, code: failure.code));
        },
        (session) async {
          await _persistSession(session);
          _scheduleTokenRefresh(session);
          _logger.i('[Session] Faculty login success: ${session.user.username}');
          emit(SessionAuthenticated(session: session));
          add(SessionPermissionsLoaded(userId: session.user.id));
        },
      );
    } catch (e) {
      _logger.e('[Session] Faculty login exception: $e');
      emit(SessionError(message: 'An unexpected error occurred. Please try again.'));
    }
  }

  // ── Logout ────────────────────────────────────────────────────────
  Future<void> _onSessionLogout(
    SessionLogout event,
    Emitter<SessionState> emit,
  ) async {
    emit(const SessionLoading(message: 'Signing out…'));
    try {
      final sessionJson = await _secureStorage.read(key: AppConfig.sessionKey);
      if (sessionJson != null) {
        final session = SessionModel.fromJson(
          jsonDecode(sessionJson) as Map<String, dynamic>,
        );
        // Notify server (fire-and-forget)
        await _authRepository.logout(session.accessToken).catchError((_) {});
      }
    } catch (_) {}

    _tokenRefreshTimer?.cancel();
    await _clearSession();
    _logger.i('[Session] Logged out');
    emit(const SessionUnauthenticated());
  }

  // ── Token Refresh ─────────────────────────────────────────────────
  Future<void> _onSessionRefreshToken(
    SessionRefreshToken event,
    Emitter<SessionState> emit,
  ) async {
    try {
      final result = await _authRepository.refreshToken(event.refreshToken);
      result.fold(
        (failure) async {
          _logger.w('[Session] Token refresh failed → logout');
          await _clearSession();
          emit(const SessionUnauthenticated());
        },
        (newSession) async {
          await _persistSession(newSession);
          _scheduleTokenRefresh(newSession);
          _logger.i('[Session] Token refreshed successfully');
          emit(SessionAuthenticated(session: newSession));
        },
      );
    } catch (e) {
      _logger.e('[Session] Token refresh exception: $e');
      await _clearSession();
      emit(const SessionUnauthenticated());
    }
  }

  // ── Load Permissions (fn_HasPermission via API) ───────────────────
  Future<void> _onSessionPermissionsLoaded(
    SessionPermissionsLoaded event,
    Emitter<SessionState> emit,
  ) async {
    final current = state;
    if (current is! SessionAuthenticated) return;

    try {
      final result = await _authRepository.loadPermissions(
        current.session.accessToken,
      );
      result.fold(
        (failure) => _logger.w('[Session] Permissions load failed: ${failure.message}'),
        (permissions) async {
          final updatedSession = current.session.copyWith(permissions: permissions);
          await _persistSession(updatedSession);
          _logger.i('[Session] Loaded ${permissions.length} permission entries');
          emit(SessionAuthenticated(session: updatedSession));
        },
      );
    } catch (e) {
      _logger.e('[Session] Permissions load exception: $e');
    }
  }

  // ── Check single permission (fn_HasPermission) ────────────────────
  Future<void> _onSessionPermissionChecked(
    SessionPermissionChecked event,
    Emitter<SessionState> emit,
  ) async {
    final current = state;
    if (current is! SessionAuthenticated) return;

    // First check local cache
    final cached = current.session.permissions[event.featureCode];
    if (cached != null) {
      emit(SessionPermissionResult(
        session: current.session,
        featureCode: event.featureCode,
        permission: cached,
      ));
      return;
    }

    // Fetch from API (calls fn_HasPermission on server)
    try {
      final result = await _authRepository.checkPermission(
        current.session.accessToken,
        event.featureCode,
      );
      result.fold(
        (failure) => emit(SessionPermissionResult(
          session: current.session,
          featureCode: event.featureCode,
          permission: null, // NA — deny
        )),
        (perm) {
          final updatedPerms = Map<String, PermissionModel>.from(
            current.session.permissions,
          )..[event.featureCode] = perm;
          final updatedSession = current.session.copyWith(permissions: updatedPerms);
          emit(SessionPermissionResult(
            session: updatedSession,
            featureCode: event.featureCode,
            permission: perm,
          ));
        },
      );
    } catch (e) {
      emit(SessionPermissionResult(
        session: current.session,
        featureCode: event.featureCode,
        permission: null,
      ));
    }
  }

  // ── User Updated ──────────────────────────────────────────────────
  void _onSessionUserUpdated(
    SessionUserUpdated event,
    Emitter<SessionState> emit,
  ) {
    final current = state;
    if (current is! SessionAuthenticated) return;
    final updatedSession = SessionModel(
      user: event.user,
      accessToken: current.session.accessToken,
      refreshToken: current.session.refreshToken,
      expiresAt: current.session.expiresAt,
      loginType: current.session.loginType,
      permissions: current.session.permissions,
    );
    emit(SessionAuthenticated(session: updatedSession));
  }

  // ── Session Expired ────────────────────────────────────────────────
  Future<void> _onSessionExpired(
    SessionExpired event,
    Emitter<SessionState> emit,
  ) async {
    _tokenRefreshTimer?.cancel();
    await _clearSession();
    emit(const SessionUnauthenticated(reason: 'Session expired. Please sign in again.'));
  }

  // ── Helpers ───────────────────────────────────────────────────────
  Future<void> _persistSession(SessionModel session) async {
    await _secureStorage.write(
      key: AppConfig.sessionKey,
      value: jsonEncode(session.toJson()),
    );
    await _secureStorage.write(
      key: AppConfig.accessTokenKey,
      value: session.accessToken,
    );
    if (session.refreshToken != null) {
      await _secureStorage.write(
        key: AppConfig.refreshTokenKey,
        value: session.refreshToken!,
      );
    }
  }

  Future<void> _clearSession() async {
    await _secureStorage.delete(key: AppConfig.sessionKey);
    await _secureStorage.delete(key: AppConfig.accessTokenKey);
    await _secureStorage.delete(key: AppConfig.refreshTokenKey);
  }

  void _scheduleTokenRefresh(SessionModel session) {
    _tokenRefreshTimer?.cancel();
    final timeUntilExpiry = session.expiresAt.difference(DateTime.now());
    final refreshIn = timeUntilExpiry - const Duration(minutes: 5);

    if (refreshIn.isNegative) return;

    _tokenRefreshTimer = Timer(refreshIn, () {
      if (session.refreshToken != null) {
        add(SessionRefreshToken(refreshToken: session.refreshToken!));
      } else {
        add(const SessionExpired());
      }
    });
  }

  @override
  Future<void> close() {
    _tokenRefreshTimer?.cancel();
    return super.close();
  }

  // ── Public helpers for UI ──────────────────────────────────────────
  SessionModel? get currentSession =>
      state is SessionAuthenticated ? (state as SessionAuthenticated).session : null;

  bool get isAuthenticated => state is SessionAuthenticated;

  bool canAccess(String featureCode, {String action = 'view'}) =>
      currentSession?.can(featureCode, action: action) ?? false;
}
