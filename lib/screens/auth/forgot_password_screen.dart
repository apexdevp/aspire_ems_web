// lib/screens/auth/forgot_password_screen.dart
// Minimal placeholder. The AuthBloc has the AuthForgotPassword event ready;
// wire this UI when needed.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/auth/auth_bloc.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot password'),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F4C75)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/login')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: BlocConsumer<AuthBloc, AuthState>(
              listener: (ctx, s) {
                if (s is AuthError) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(s.message),
                        backgroundColor: Colors.red.shade600));
                }
                if (s is AuthForgotPasswordSuccess) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text('Reset link sent to ${s.sentTo}.')));
                }
              },
              builder: (ctx, s) {
                final loading = s is AuthLoading;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        labelText: 'Email or username',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: loading ? null : () {
                          if (_ctrl.text.trim().isEmpty) return;
                          ctx.read<AuthBloc>().add(AuthForgotPassword(
                              emailOrUsername: _ctrl.text.trim()));
                        },
                        child: Text(loading ? 'Sending…' : 'Send reset link'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
