// lib/blocs/auth/auth_bloc.dart
// Aspire ERP — Auth BLoC
// Handles company registration, forgot password (separate from session)

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';
import '../../repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthInitial()) {
    on<AuthRegisterCompany>(_onRegisterCompany);
    on<AuthForgotPassword>(_onForgotPassword);
    on<AuthResetForm>(_onResetForm);
  }

  // ── Register Company (calls sp_RegisterCompany via API) ───────────
  Future<void> _onRegisterCompany(
    AuthRegisterCompany event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Registering company…'));
    try {
      final result = await _authRepository.registerCompany(event.request);
      result.fold(
        (failure) =>
            emit(AuthError(message: failure.message, code: failure.code)),
        (response) {
          // .NET API returns { success, message, data: { companyCode, companyName, … } }
          // — but the repository sometimes hands the inner `data` directly, so
          // try both shapes.
          final body = (response['data'] is Map)
              ? Map<String, dynamic>.from(response['data'] as Map)
              : response;

          emit(AuthRegisterSuccess(
            companyCode:
                (body['companyCode'] ?? body['company_code'] ?? '').toString(),
            companyName: (body['companyName'] ??
                    body['company_name'] ??
                    event.request.companyName)
                .toString(),
            adminEmail: event.request.adminEmail,
            message: (response['message'] ??
                    body['message'] ??
                    'Company registered successfully!')
                .toString(),
          ));
        },
      );
    } catch (e) {
      emit(AuthError(
          message: 'Registration failed. Please try again. Error: $e'));
    }
  }

  // ── Forgot Password ────────────────────────────────────────────────
  Future<void> _onForgotPassword(
    AuthForgotPassword event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Sending reset link…'));
    try {
      final result = await _authRepository.forgotPassword(
        ForgotPasswordRequest(emailOrUsername: event.emailOrUsername),
      );
      result.fold(
        (failure) => emit(AuthError(message: failure.message)),
        (_) => emit(AuthForgotPasswordSuccess(
          sentTo: event.emailOrUsername,
        )),
      );
    } catch (e) {
      emit(const AuthError(
          message: 'Could not send reset link. Please try again.'));
    }
  }

  void _onResetForm(AuthResetForm event, Emitter<AuthState> emit) {
    emit(const AuthInitial());
  }
}
