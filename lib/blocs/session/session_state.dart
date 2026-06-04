// lib/blocs/session/session_state.dart
part of 'session_bloc.dart';

abstract class SessionState extends Equatable {
  const SessionState();
  @override
  List<Object?> get props => [];
}

/// App just launched, session not yet determined
class SessionInitial extends SessionState {
  const SessionInitial();
}

/// Any async session operation in progress
class SessionLoading extends SessionState {
  final String message;
  const SessionLoading({this.message = 'Loading…'});
  @override
  List<Object?> get props => [message];
}

/// User is authenticated with a valid session
class SessionAuthenticated extends SessionState {
  final SessionModel session;
  const SessionAuthenticated({required this.session});

  UserModel get user => session.user;
  bool get isAdmin => user.isAdmin;
  bool get isFaculty => user.isFaculty;
  String get loginType => session.loginType;

  @override
  List<Object?> get props => [session];
}

/// User is not authenticated
class SessionUnauthenticated extends SessionState {
  final String? reason;
  const SessionUnauthenticated({this.reason});
  @override
  List<Object?> get props => [reason];
}

/// Error during a session operation (login failure, etc.)
class SessionError extends SessionState {
  final String message;
  final String? code;
  const SessionError({required this.message, this.code});
  @override
  List<Object?> get props => [message, code];
}

/// Result of a specific fn_HasPermission check
class SessionPermissionResult extends SessionAuthenticated {
  final String featureCode;
  final PermissionModel? permission; // null = NA (deny)

  const SessionPermissionResult({
    required SessionModel session,
    required this.featureCode,
    required this.permission,
  }) : super(session: session);

  bool get hasAccess => permission != null && permission!.hasAnyAccess;

  @override
  List<Object?> get props => [session, featureCode, permission];
}
