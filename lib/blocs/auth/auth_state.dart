// lib/blocs/auth/auth_state.dart
part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  final String message;
  const AuthLoading({this.message = 'Processing…'});
  @override
  List<Object?> get props => [message];
}

class AuthRegisterSuccess extends AuthState {
  final String companyCode;
  final String companyName;
  final String adminEmail;
  final String message;
  const AuthRegisterSuccess({
    required this.companyCode,
    required this.companyName,
    required this.adminEmail,
    required this.message,
  });
  @override
  List<Object?> get props => [companyCode, adminEmail];
}

class AuthForgotPasswordSuccess extends AuthState {
  final String sentTo;
  const AuthForgotPasswordSuccess({required this.sentTo});
  @override
  List<Object?> get props => [sentTo];
}

class AuthError extends AuthState {
  final String message;
  final String? code;
  const AuthError({required this.message, this.code});
  @override
  List<Object?> get props => [message, code];
}
