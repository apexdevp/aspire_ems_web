// lib/blocs/session/session_event.dart
part of 'session_bloc.dart';

abstract class SessionEvent extends Equatable {
  const SessionEvent();
  @override
  List<Object?> get props => [];
}

/// Fired on app start — tries to restore a persisted session
class SessionStarted extends SessionEvent {
  const SessionStarted();
}

/// Admin login (Company Admin, Principal, HOD, etc.)
class SessionLogin extends SessionEvent {
  final String emailOrUsername;
  final String password;
  final bool rememberMe;

  const SessionLogin({
    required this.emailOrUsername,
    required this.password,
    this.rememberMe = true,
  });

  @override
  List<Object?> get props => [emailOrUsername, rememberMe];
}

/// Faculty login (Teacher, Counsellor, Cashier, etc.)
class SessionFacultyLogin extends SessionEvent {
  final String employeeIdOrEmail;
  final String password;
  final bool rememberMe;

  const SessionFacultyLogin({
    required this.employeeIdOrEmail,
    required this.password,
    this.rememberMe = true,
  });

  @override
  List<Object?> get props => [employeeIdOrEmail, rememberMe];
}

/// User explicitly logs out
class SessionLogout extends SessionEvent {
  const SessionLogout();
}

/// Refresh access token using refresh token
class SessionRefreshToken extends SessionEvent {
  final String refreshToken;
  const SessionRefreshToken({required this.refreshToken});
  @override
  List<Object?> get props => [refreshToken];
}

/// Load full permission map for current user (all features)
class SessionPermissionsLoaded extends SessionEvent {
  final int userId;
  const SessionPermissionsLoaded({required this.userId});
  @override
  List<Object?> get props => [userId];
}

/// Check permission for a specific feature code via fn_HasPermission
class SessionPermissionChecked extends SessionEvent {
  final String featureCode;
  const SessionPermissionChecked({required this.featureCode});
  @override
  List<Object?> get props => [featureCode];
}

/// Update user profile info in session without re-login
class SessionUserUpdated extends SessionEvent {
  final UserModel user;
  const SessionUserUpdated({required this.user});
  @override
  List<Object?> get props => [user];
}

/// Token expired and cannot be refreshed
class SessionExpired extends SessionEvent {
  const SessionExpired();
}
