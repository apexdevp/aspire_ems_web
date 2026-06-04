// lib/models/user_model.dart
// Aspire ERP - Core domain models matching SQL schema from documentation

import 'package:equatable/equatable.dart';

// ══════════════════════════════════════════════════════════════
// UserModel — maps to dbo.users table
// ══════════════════════════════════════════════════════════════
class UserModel extends Equatable {
  final int id;
  final String publicId;
  final String username;
  final String email;
  final String? firstName;
  final String? lastName;
  final int companyId;
  final String? companyCode;
  final String? companyName;
  final int? instituteId;
  final List<UserRoleModel> roles;
  final String status;
  final DateTime? lastLogin;

  const UserModel({
    required this.id,
    required this.publicId,
    required this.username,
    required this.email,
    this.firstName,
    this.lastName,
    required this.companyId,
    this.companyCode,
    this.companyName,
    this.instituteId,
    this.roles = const [],
    this.status = 'ACTIVE',
    this.lastLogin,
  });

  String get fullName =>
      '${firstName ?? ''} ${lastName ?? ''}'.trim().isEmpty
          ? username
          : '${firstName ?? ''} ${lastName ?? ''}'.trim();

  String get initials {
    if (firstName != null && lastName != null) {
      return '${firstName![0]}${lastName![0]}'.toUpperCase();
    }
    return username.substring(0, 2).toUpperCase();
  }

  bool get isAdmin => roles.any(
        (r) => ['COMPANY_ADMIN', 'PRINCIPAL', 'VICE_PRINCIPAL',
                 'HOD', 'TRUSTEE'].contains(r.roleCode),
      );

  bool get isFaculty => roles.any(
        (r) => ['TEACHER', 'HOD', 'COUNSELLOR', 'LIBRARIAN',
                 'HOSTEL_WARDEN'].contains(r.roleCode),
      );

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as int,
        publicId: json['public_id'] as String,
        username: json['username'] as String,
        email: json['email'] as String,
        firstName: json['first_name'] as String?,
        lastName: json['last_name'] as String?,
        companyId: json['company_id'] as int,
        companyCode: json['company_code'] as String?,
        companyName: json['company_name'] as String?,
        instituteId: json['institute_id'] as int?,
        roles: (json['roles'] as List<dynamic>? ?? [])
            .map((r) => UserRoleModel.fromJson(r as Map<String, dynamic>))
            .toList(),
        status: json['status'] as String? ?? 'ACTIVE',
        lastLogin: json['last_login'] != null
            ? DateTime.parse(json['last_login'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'public_id': publicId,
        'username': username,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'company_id': companyId,
        'company_code': companyCode,
        'company_name': companyName,
        'institute_id': instituteId,
        'roles': roles.map((r) => r.toJson()).toList(),
        'status': status,
        'last_login': lastLogin?.toIso8601String(),
      };

  UserModel copyWith({
    String? companyCode,
    String? companyName,
    List<UserRoleModel>? roles,
    DateTime? lastLogin,
  }) =>
      UserModel(
        id: id,
        publicId: publicId,
        username: username,
        email: email,
        firstName: firstName,
        lastName: lastName,
        companyId: companyId,
        companyCode: companyCode ?? this.companyCode,
        companyName: companyName ?? this.companyName,
        instituteId: instituteId,
        roles: roles ?? this.roles,
        status: status,
        lastLogin: lastLogin ?? this.lastLogin,
      );

  @override
  List<Object?> get props => [id, publicId, username, companyId, status];
}

// ══════════════════════════════════════════════════════════════
// UserRoleModel — maps to dbo.user_roles + dbo.roles
// ══════════════════════════════════════════════════════════════
class UserRoleModel extends Equatable {
  final int roleId;
  final String roleCode;
  final String roleName;
  final String scope; // COMPANY | INSTITUTE | CLASS | GLOBAL
  final int? instituteId;
  final int? classId;
  final String status;

  const UserRoleModel({
    required this.roleId,
    required this.roleCode,
    required this.roleName,
    required this.scope,
    this.instituteId,
    this.classId,
    this.status = 'ACTIVE',
  });

  factory UserRoleModel.fromJson(Map<String, dynamic> json) => UserRoleModel(
        roleId: json['role_id'] as int,
        roleCode: json['role_code'] as String,
        roleName: json['role_name'] as String,
        scope: json['scope'] as String,
        instituteId: json['institute_id'] as int?,
        classId: json['class_id'] as int?,
        status: json['status'] as String? ?? 'ACTIVE',
      );

  Map<String, dynamic> toJson() => {
        'role_id': roleId,
        'role_code': roleCode,
        'role_name': roleName,
        'scope': scope,
        'institute_id': instituteId,
        'class_id': classId,
        'status': status,
      };

  @override
  List<Object?> get props => [roleId, roleCode, scope];
}

// ══════════════════════════════════════════════════════════════
// PermissionModel — maps to fn_HasPermission TVF result
// Exactly 10 boolean columns as defined in the document
// ══════════════════════════════════════════════════════════════
class PermissionModel extends Equatable {
  final String featureCode;
  final int canView;
  final int canSelf;
  final int canCreate;
  final int canUpdate;
  final int canDelete;
  final int canApprove;
  final int canExport;
  final int isFull;
  final int isRestricted;
  final int auditOnly;

  const PermissionModel({
    required this.featureCode,
    this.canView = 0,
    this.canSelf = 0,
    this.canCreate = 0,
    this.canUpdate = 0,
    this.canDelete = 0,
    this.canApprove = 0,
    this.canExport = 0,
    this.isFull = 0,
    this.isRestricted = 0,
    this.auditOnly = 0,
  });

  bool get hasAnyAccess =>
      canView == 1 || canCreate == 1 || canApprove == 1 || isFull == 1;

  String get accessSummary {
    if (isFull == 1) return 'F';
    final codes = <String>[];
    if (canView == 1) codes.add('V');
    if (canSelf == 1) codes.add('S');
    if (canCreate == 1) codes.add('C');
    if (canUpdate == 1) codes.add('U');
    if (canDelete == 1) codes.add('D');
    if (canApprove == 1) codes.add('A');
    if (canExport == 1) codes.add('E');
    return codes.isEmpty ? 'NA' : codes.join(',');
  }

  factory PermissionModel.fromJson(Map<String, dynamic> json) =>
      PermissionModel(
        featureCode: json['feature_code'] as String? ?? '',
        canView: json['can_view'] as int? ?? 0,
        canSelf: json['can_self'] as int? ?? 0,
        canCreate: json['can_create'] as int? ?? 0,
        canUpdate: json['can_update'] as int? ?? 0,
        canDelete: json['can_delete'] as int? ?? 0,
        canApprove: json['can_approve'] as int? ?? 0,
        canExport: json['can_export'] as int? ?? 0,
        isFull: json['is_full'] as int? ?? 0,
        isRestricted: json['is_restricted'] as int? ?? 0,
        auditOnly: json['audit_only'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [featureCode, canView, canCreate, isFull];
}

// ══════════════════════════════════════════════════════════════
// SessionModel — full session stored securely
// ══════════════════════════════════════════════════════════════
class SessionModel extends Equatable {
  final UserModel user;
  final String accessToken;
  final String? refreshToken;
  final DateTime expiresAt;
  final String loginType; // 'admin' | 'faculty'
  final Map<String, PermissionModel> permissions; // featureCode → perm

  const SessionModel({
    required this.user,
    required this.accessToken,
    this.refreshToken,
    required this.expiresAt,
    required this.loginType,
    this.permissions = const {},
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool get isValid => !isExpired && accessToken.isNotEmpty;

  PermissionModel? getPermission(String featureCode) =>
      permissions[featureCode];

  bool can(String featureCode, {String action = 'view'}) {
    final perm = permissions[featureCode];
    if (perm == null) return false;
    if (perm.isFull == 1) return true;
    switch (action.toLowerCase()) {
      case 'view':    return perm.canView == 1;
      case 'create':  return perm.canCreate == 1;
      case 'update':  return perm.canUpdate == 1;
      case 'delete':  return perm.canDelete == 1;
      case 'approve': return perm.canApprove == 1;
      case 'export':  return perm.canExport == 1;
      default:        return false;
    }
  }

  factory SessionModel.fromJson(Map<String, dynamic> json) => SessionModel(
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String?,
        expiresAt: DateTime.parse(json['expires_at'] as String),
        loginType: json['login_type'] as String? ?? 'admin',
        permissions: (json['permissions'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(
            k,
            PermissionModel.fromJson(v as Map<String, dynamic>),
          ),
        ),
      );

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'expires_at': expiresAt.toIso8601String(),
        'login_type': loginType,
        'permissions': permissions
            .map((k, v) => MapEntry(k, _permToJson(v))),
      };

  Map<String, dynamic> _permToJson(PermissionModel p) => {
        'feature_code': p.featureCode,
        'can_view': p.canView,
        'can_self': p.canSelf,
        'can_create': p.canCreate,
        'can_update': p.canUpdate,
        'can_delete': p.canDelete,
        'can_approve': p.canApprove,
        'can_export': p.canExport,
        'is_full': p.isFull,
        'is_restricted': p.isRestricted,
        'audit_only': p.auditOnly,
      };

  SessionModel copyWith({Map<String, PermissionModel>? permissions}) =>
      SessionModel(
        user: user,
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresAt: expiresAt,
        loginType: loginType,
        permissions: permissions ?? this.permissions,
      );

  @override
  List<Object?> get props => [user, accessToken, expiresAt, loginType];
}

// ══════════════════════════════════════════════════════════════
// AuthRequest models
// ══════════════════════════════════════════════════════════════
class LoginRequest {
  final String emailOrUsername;
  final String password;
  final bool rememberMe;
  final String loginType; // 'admin' | 'faculty'

  const LoginRequest({
    required this.emailOrUsername,
    required this.password,
    this.rememberMe = true,
    required this.loginType,
  });

  Map<String, dynamic> toJson() => {
        'email_or_username': emailOrUsername,
        'password': password,
        'remember_me': rememberMe,
        'login_type': loginType,
      };
}

// ══════════════════════════════════════════════════════════════
// RegisterRequest — maps 1:1 to RegisterCompanyRequestDto (.NET API).
// Field names + JSON keys are camelCase to match the controller.
// ══════════════════════════════════════════════════════════════
class RegisterRequest {
  // Company
  final String  companyName;
  final String? legalName;
  final String  tenantType;     // SAAS | WHITE_LABEL | ENTERPRISE
  final String  domain;         // lowercase, letters/digits/hyphen
  final String? customDomain;

  // Contact
  final String  contactPerson;
  final String  contactEmail;
  final String  contactMobile;

  // Address
  final String? addressLine;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;

  // Tax
  final String? gstNumber;
  final String? panNumber;

  // Admin user
  final String  adminUsername;
  final String  adminEmail;
  final String? adminMobile;
  final String  adminFirstName;
  final String? adminLastName;
  final String  password;

  // Head office
  final String  headOfficeCode;
  final String? headOfficeName;

  const RegisterRequest({
    required this.companyName,
    this.legalName,
    this.tenantType = 'SAAS',
    required this.domain,
    this.customDomain,
    required this.contactPerson,
    required this.contactEmail,
    required this.contactMobile,
    this.addressLine,
    this.city,
    this.state,
    this.country = 'India',
    this.postalCode,
    this.gstNumber,
    this.panNumber,
    required this.adminUsername,
    required this.adminEmail,
    this.adminMobile,
    required this.adminFirstName,
    this.adminLastName,
    required this.password,
    this.headOfficeCode = 'HO',
    this.headOfficeName,
  });

  Map<String, dynamic> toJson() => {
        'companyName':    companyName,
        'legalName':      legalName,
        'tenantType':     tenantType,
        'domain':         domain,
        'customDomain':   customDomain,
        'contactPerson':  contactPerson,
        'contactEmail':   contactEmail,
        'contactMobile':  contactMobile,
        'addressLine':    addressLine,
        'city':           city,
        'state':          state,
        'country':        country,
        'postalCode':     postalCode,
        'gstNumber':      gstNumber,
        'panNumber':      panNumber,
        'adminUsername':  adminUsername,
        'adminEmail':     adminEmail,
        'adminMobile':    adminMobile,
        'adminFirstName': adminFirstName,
        'adminLastName':  adminLastName,
        'password':       password,
        'headOfficeCode': headOfficeCode,
        'headOfficeName': headOfficeName,
      };
}

class ForgotPasswordRequest {
  final String emailOrUsername;

  const ForgotPasswordRequest({required this.emailOrUsername});

  Map<String, dynamic> toJson() => {'email_or_username': emailOrUsername};
}

// ══════════════════════════════════════════════════════════════
// DashboardStats model
// ══════════════════════════════════════════════════════════════
class DashboardStats extends Equatable {
  final int totalStudents;
  final double feeCollected;
  final double avgAttendance;
  final int pendingAdmissions;
  final String companyCode;
  final String companyName;
  final int branchCount;
  final int userCount;

  const DashboardStats({
    this.totalStudents = 0,
    this.feeCollected = 0,
    this.avgAttendance = 0,
    this.pendingAdmissions = 0,
    this.companyCode = '',
    this.companyName = '',
    this.branchCount = 0,
    this.userCount = 0,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
        totalStudents: json['total_students'] as int? ?? 0,
        feeCollected: (json['fee_collected'] as num?)?.toDouble() ?? 0,
        avgAttendance: (json['avg_attendance'] as num?)?.toDouble() ?? 0,
        pendingAdmissions: json['pending_admissions'] as int? ?? 0,
        companyCode: json['company_code'] as String? ?? '',
        companyName: json['company_name'] as String? ?? '',
        branchCount: json['branch_count'] as int? ?? 0,
        userCount: json['user_count'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [totalStudents, feeCollected, companyCode];
}
