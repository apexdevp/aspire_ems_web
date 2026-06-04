// lib/config/app_config.dart
// Aspire ERP - App Configuration
// Matches .NET REST API base URLs and environment settings

class AppConfig {
  AppConfig._();

  // ── API Base URLs ──────────────────────────────────────
  static const String devBaseUrl = 'http://localhost:5001/api/v1';
  static const String stagingBaseUrl =
      'https://staging-api.aspire-erp.com/api/v1';
  static const String prodBaseUrl =
      'https://aspireemsapp.sysconn.ai/api/v1'; // Manoj 01-06-2026 //'https://api.aspire-erp.com/api/v1';

  static const String baseUrl =
      prodBaseUrl; // Manoj 01-06-2026 //devBaseUrl; // Switch per environment

  // ── App Info ───────────────────────────────────────────
  static const String appName = 'Aspire ERP';
  static const String appVersion = '3.0.0';
  static const String appTagline = 'SaaS Foundation v3.0';

  // ── JWT / Session ─────────────────────────────────────
  static const String accessTokenKey = 'aspire_access_token';
  static const String refreshTokenKey = 'aspire_refresh_token';
  static const String sessionKey = 'aspire_session';
  static const String userKey = 'aspire_user';
  static const int tokenExpiryDays = 30;

  // ── Timeout ───────────────────────────────────────────
  static const int connectTimeoutMs = 30000;
  static const int receiveTimeoutMs = 30000;

  // ── API Endpoints ─────────────────────────────────────
  static const String loginEndpoint = '/auth/login';
  static const String facultyLoginEndpoint = '/auth/faculty-login';
  static const String refreshEndpoint = '/auth/refresh';
  static const String logoutEndpoint = '/auth/logout';
  static const String registerEndpoint = '/companies/register';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String resetPasswordEndpoint = '/auth/reset-password';
  static const String permissionsEndpoint = '/auth/permissions';
  static const String hasPermissionEndpoint = '/auth/has-permission';
  static const String dashboardEndpoint = '/dashboard';
  static const String modulesEndpoint = '/modules';
  static const String usersEndpoint = '/users';
  static const String rolesEndpoint = '/roles';

  // ── RBAC Roles (from document - 17 system roles) ──────
  static const String roleCompanyAdmin = 'COMPANY_ADMIN';
  static const String rolePrincipal = 'PRINCIPAL';
  static const String roleVicePrincipal = 'VICE_PRINCIPAL';
  static const String roleHOD = 'HOD';
  static const String roleAccountant = 'ACCOUNTANT';
  static const String roleTeacher = 'TEACHER';
  static const String roleCounsellor = 'COUNSELLOR';
  static const String roleStudent = 'STUDENT';
  static const String roleParent = 'PARENT';
  static const String roleTrustee = 'TRUSTEE';
  static const String roleAdmissionOfficer = 'ADMISSION_OFFICER';
  static const String roleCashier = 'CASHIER';
  static const String roleHRAdmin = 'HR_ADMIN';
  static const String roleLibrarian = 'LIBRARIAN';
  static const String roleTransportManager = 'TRANSPORT_MANAGER';
  static const String roleHostelWarden = 'HOSTEL_WARDEN';
  static const String roleSupportHelpdesk = 'SUPPORT_HELPDESK';

  // Admin roles (for Admin tab login)
  static const List<String> adminRoles = [
    roleCompanyAdmin,
    rolePrincipal,
    roleVicePrincipal,
    roleHOD,
    roleAccountant,
    roleTrustee,
    roleHRAdmin,
    roleAdmissionOfficer,
    roleTransportManager,
  ];

  // Faculty roles (for Faculty tab login)
  static const List<String> facultyRoles = [
    roleTeacher,
    roleCounsellor,
    roleLibrarian,
    roleHostelWarden,
    roleSupportHelpdesk,
    roleCashier,
  ];

  // ── 22 Modules (from document) ─────────────────────────
  static const List<String> allModules = [
    'ENQUIRY',
    'ADMISSIONS',
    'SIS',
    'MASTER_DATA',
    'ATTENDANCE',
    'TIMETABLE',
    'CURRICULUM',
    'FEES',
    'EXAMS',
    'ASSIGNMENTS',
    'HR_STAFF',
    'NOTIFICATIONS',
    'TRANSPORT',
    'EVENTS',
    'DOCUMENTS',
    'REPORTS',
    'AUTH_RBAC',
    'PAYROLL',
    'MIS',
    'HELPDESK',
    'MEDIA',
    'MOBILE_APP',
  ];
}
