// lib/main.dart
// Aspire ERP — App Entry Point
// Wires up BLoC providers, DI, and routing

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'blocs/session/session_bloc.dart';
import 'blocs/auth/auth_bloc.dart';
import 'repositories/auth_repository.dart';
import 'services/api_service.dart';
import 'core/network/dio_client.dart';
import 'features/enquiry/bloc/enquiry_bloc.dart';
import 'features/enquiry/data/repositories/enquiry_repository.dart';
import 'features/enquiry/presentation/pages/enquiry_form_page.dart';
import 'features/enquiry/presentation/pages/enquiry_list_page.dart';
import 'features/enquiry/presentation/pages/enquiry_detail_page.dart';
import 'features/application/bloc/application_bloc.dart';
import 'features/application/data/repositories/application_repository.dart';
import 'features/application/presentation/pages/application_form_page.dart';
import 'features/application/presentation/pages/application_list_page.dart';
import 'features/application/presentation/pages/application_detail_page.dart';
import 'features/admission/bloc/admission_bloc.dart';
import 'features/admission/data/repositories/admission_repository.dart';
import 'features/admission/presentation/pages/admission_payment_page.dart';
import 'features/admission/presentation/pages/admission_receipt_page.dart';
import 'features/teacher/bloc/teacher_bloc.dart';
import 'features/teacher/data/repositories/teacher_repository.dart';
import 'features/teacher/presentation/pages/teacher_dashboard_page.dart';
import 'screens/auth/login_screen.dart';
import 'features/company/presentation/pages/company_register_page.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AspireERPApp());
}

class AspireERPApp extends StatelessWidget {
  const AspireERPApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ── Dependency Wiring ─────────────────────────────────────────
    final apiService     = ApiService();
    final secureStorage  = const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    );
    final authRepository = AuthRepositoryImpl(apiService: apiService);

    // Shared Dio instance for all feature repositories (M2+)
    final dio = DioClient.create(secureStorage: secureStorage);
    final enquiryRepository     = EnquiryRepository(dio);
    final applicationRepository = ApplicationRepository(dio);
    final admissionRepository   = AdmissionRepository(dio);
    final teacherRepository     = TeacherRepository(dio);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<EnquiryRepository>.value(value: enquiryRepository),
        RepositoryProvider<ApplicationRepository>.value(value: applicationRepository),
        RepositoryProvider<AdmissionRepository>.value(value: admissionRepository),
        RepositoryProvider<TeacherRepository>.value(value: teacherRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          // ── Session BLoC — global, persists entire app lifetime ──
          BlocProvider<SessionBloc>(
            create: (_) => SessionBloc(
              authRepository: authRepository,
              secureStorage: secureStorage,
            )..add(const SessionStarted()), // Auto-restore session on start
          ),
          // ── Auth BLoC — for register/forgot password flows ──────
          BlocProvider<AuthBloc>(
            create: (ctx) => AuthBloc(
              authRepository: ctx.read<AuthRepository>(),
            ),
          ),
          // ── Enquiry BLoC (M2) ─────────────────────────────────────
          BlocProvider<EnquiryBloc>(
            create: (ctx) => EnquiryBloc(ctx.read<EnquiryRepository>()),
          ),
          // ── Application BLoC (M3) ─────────────────────────────────
          BlocProvider<ApplicationBloc>(
            create: (ctx) => ApplicationBloc(ctx.read<ApplicationRepository>()),
          ),
          // ── Admission BLoC (M4) — payment / receipt / student ─────
          BlocProvider<AdmissionBloc>(
            create: (ctx) => AdmissionBloc(ctx.read<AdmissionRepository>()),
          ),
          // ── Teacher BLoC (M5) — faculty dashboard ─────────────────
          BlocProvider<TeacherBloc>(
            create: (ctx) => TeacherBloc(ctx.read<TeacherRepository>()),
          ),
        ],
        child: BlocBuilder<SessionBloc, SessionState>(
          builder: (context, sessionState) {
            return MaterialApp.router(
              title: 'Aspire ERP',
              debugShowCheckedModeBanner: false,
              theme: _buildTheme(context),
              routerConfig: _buildRouter(sessionState),
            );
          },
        ),
      ),
    );
  }

  // ── Theme (matches v2 HTML design: teal-navy) ─────────────────────
  ThemeData _buildTheme(BuildContext context) {
    const primaryColor = Color(0xFF0F4C75);
    const secondaryColor = Color(0xFF1B6CA8);

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        background: const Color(0xFFF8FAFC),
        surface: Colors.white,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        Theme.of(context).textTheme,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  // ── Router (GoRouter with session-aware redirects) ─────────────────
  GoRouter _buildRouter(SessionState sessionState) {
    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final isAuthenticated = sessionState is SessionAuthenticated;
        final isLoading = sessionState is SessionInitial || sessionState is SessionLoading;
        final loc = state.matchedLocation;

        // Routes that don't need auth (anonymous enquiry form is allowed)
        final isOnAuthPage = loc == '/login' ||
            loc == '/register' ||
            loc == '/forgot-password';
        final isAnonEnquiry = loc == '/enquiry';   // anonymous prospects can submit

        if (isLoading) return '/splash';
        if (!isAuthenticated && !isOnAuthPage && !isAnonEnquiry) return '/login';
        if (isAuthenticated && isOnAuthPage) return '/dashboard';
        return null;
      },
      routes: [
        GoRoute(path: '/splash', builder: (_, __) => const _SplashScreen()),
        GoRoute(path: '/', redirect: (_, __) => '/login'),
        GoRoute(path: '/login',           builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/register',        builder: (_, __) => const CompanyRegisterPage()),
        GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
        GoRoute(path: '/dashboard',       builder: (_, __) => const DashboardScreen()),
        // ── Enquiry (M2) ───────────────────────────────────────────
        GoRoute(path: '/enquiry',         builder: (_, __) => const EnquiryFormPage()),
        GoRoute(path: '/enquiry/list',    builder: (_, __) => const EnquiryListPage()),
        GoRoute(
          path: '/enquiry/:id',
          builder: (ctx, state) {
            final raw = state.pathParameters['id'];
            final id  = int.tryParse(raw ?? '') ?? 0;
            return EnquiryDetailPage(enquiryId: id);
          },
        ),
        // ── Application (M3) ───────────────────────────────────────
        GoRoute(path: '/application/list', builder: (_, __) => const ApplicationListPage()),
        GoRoute(
          path: '/application/new',
          builder: (ctx, state) {
            final raw = state.uri.queryParameters['enquiryId'];
            final eId = int.tryParse(raw ?? '');
            return ApplicationFormPage(enquiryId: eId);
          },
        ),
        GoRoute(
          path: '/application/:id',
          builder: (ctx, state) {
            final raw = state.pathParameters['id'];
            final id  = int.tryParse(raw ?? '') ?? 0;
            return ApplicationDetailPage(applicationId: id);
          },
        ),
        // ── Admission / Payment (M4) ────────────────────────────────
        GoRoute(
          path: '/admission/:id/pay',
          builder: (ctx, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return AdmissionPaymentPage(applicationId: id);
          },
        ),
        GoRoute(
          path: '/admission/:id/receipt/:rid',
          builder: (ctx, state) {
            final id  = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            final rid = int.tryParse(state.pathParameters['rid'] ?? '') ?? 0;
            return AdmissionReceiptPage(applicationId: id, receiptId: rid);
          },
        ),
        // ── Teacher / Counsellor (M5) ───────────────────────────────
        GoRoute(path: '/teacher', builder: (_, __) => const TeacherDashboardPage()),
      ],
    );
  }
}

// ── Splash screen while session restores ─────────────────────────────
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F4C75),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: const Icon(Icons.school, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 20),
            Text(
              'Aspire ERP',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'SaaS Foundation v3.0',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 36),
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                color: Colors.white60,
                strokeWidth: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
