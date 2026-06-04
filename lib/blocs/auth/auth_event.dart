// lib/blocs/auth/auth_event.dart
part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthRegisterCompany extends AuthEvent {
  final RegisterRequest request;
  const AuthRegisterCompany({required this.request});
  @override
  List<Object?> get props => [request.adminEmail];
}

class AuthForgotPassword extends AuthEvent {
  final String emailOrUsername;
  const AuthForgotPassword({required this.emailOrUsername});
  @override
  List<Object?> get props => [emailOrUsername];
}

class AuthResetForm extends AuthEvent {
  const AuthResetForm();
}
