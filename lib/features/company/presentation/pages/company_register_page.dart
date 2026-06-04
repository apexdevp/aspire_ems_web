// lib/features/company/presentation/pages/company_register_page.dart
//
// Aspire ERP — Company / Institution Registration  (M5.5)
//
// UI re-skin to match the Aspire ERP HTML design (aspire-erp-v2_7.html).
// Business logic preserved verbatim:
//   • All 22 controllers + _tenantType + _showPw + _step.
//   • _validateSection / _submit / _nullIfEmpty / _upperCase regex
//     constants are untouched.
//   • AuthBloc.add(AuthRegisterCompany(...)) request is identical —
//     every RegisterRequest field is still populated the same way.
//   • Success state still listens to AuthRegisterSuccess and renders
//     companyCode / companyName / adminEmail.
//   • context.go('/login') for "Sign in here" / "Proceed to Login".
//   • Navigator.of(context).pop() preserved as conditional back arrow.
//
// Visual changes only:
//   • Replaced Material Stepper with custom step-bar (5 nodes joined by
//     lines, animated done/active states).
//   • Wrapped the form in the auth-wrap shell (deep-teal left brand
//     panel + smoke form area) — collapses to single column below 880px.
//   • Re-styled every text field, dropdown and button to match the
//     HTML's .finput / .btn-primary / .btn-ghost design tokens.
//   • Re-styled the review card and the success card.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../models/user_model.dart';

class CompanyRegisterPage extends StatefulWidget {
  const CompanyRegisterPage({super.key});

  @override
  State<CompanyRegisterPage> createState() => _CompanyRegisterPageState();
}

class _CompanyRegisterPageState extends State<CompanyRegisterPage> {
  int _step = 0;

  // ── Section 1: institution ───────────────────────────────────────
  final _companyNameCtrl = TextEditingController();
  final _legalNameCtrl = TextEditingController();
  String _tenantType = 'SAAS';
  final _domainCtrl = TextEditingController();
  final _customDomainCtrl = TextEditingController();

  // ── Section 2: contact ───────────────────────────────────────────
  final _contactPersonCtrl = TextEditingController();
  final _contactEmailCtrl = TextEditingController();
  final _contactMobileCtrl = TextEditingController();

  // ── Section 3: address + tax ─────────────────────────────────────
  final _addressLineCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _countryCtrl = TextEditingController(text: 'India');
  final _postalCodeCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  final _panCtrl = TextEditingController();

  // ── Section 4: admin ─────────────────────────────────────────────
  final _adminUsernameCtrl = TextEditingController();
  final _adminEmailCtrl = TextEditingController();
  final _adminMobileCtrl = TextEditingController();
  final _adminFirstNameCtrl = TextEditingController();
  final _adminLastNameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _showPw = false;

  // Tap-recogniser for the "Sign in here" inline link (cosmetic only).
  late final TapGestureRecognizer _signinRecognizer = TapGestureRecognizer()
    ..onTap = () => context.go('/login');

  @override
  void dispose() {
    for (final c in <TextEditingController>[
      _companyNameCtrl,
      _legalNameCtrl,
      _domainCtrl,
      _customDomainCtrl,
      _contactPersonCtrl,
      _contactEmailCtrl,
      _contactMobileCtrl,
      _addressLineCtrl,
      _cityCtrl,
      _stateCtrl,
      _countryCtrl,
      _postalCodeCtrl,
      _gstCtrl,
      _panCtrl,
      _adminUsernameCtrl,
      _adminEmailCtrl,
      _adminMobileCtrl,
      _adminFirstNameCtrl,
      _adminLastNameCtrl,
      _passwordCtrl,
      _confirmCtrl,
    ]) {
      c.dispose();
    }
    _signinRecognizer.dispose();
    super.dispose();
  }

  // ════════════════════════════════════════════════════════════════
  //  Validation per section  (UNCHANGED)
  // ════════════════════════════════════════════════════════════════
  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _domainRe = RegExp(r'^[a-z0-9\-]{3,100}$');
  static final _gstRe =
      RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[0-9A-Z]{1}Z[0-9A-Z]{1}$');
  static final _panRe = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');

  String? _validateSection(int s) {
    switch (s) {
      case 0:
        if (_companyNameCtrl.text.trim().length < 2) {
          return 'Institution name must be at least 2 characters.';
        }
        if (!_domainRe.hasMatch(_domainCtrl.text.trim().toLowerCase())) {
          return 'Domain must be 3-100 lowercase letters, digits, or hyphens.';
        }
        return null;
      case 1:
        if (_contactPersonCtrl.text.trim().isEmpty) {
          return 'Contact person is required.';
        }
        if (!_emailRe.hasMatch(_contactEmailCtrl.text.trim())) {
          return 'Enter a valid contact email.';
        }
        if (_contactMobileCtrl.text.trim().length < 10) {
          return 'Enter a 10-digit mobile number.';
        }
        return null;
      case 2:
        final gst = _gstCtrl.text.trim().toUpperCase();
        if (gst.isNotEmpty && !_gstRe.hasMatch(gst)) {
          return 'GST format looks wrong (15 chars).';
        }
        final pan = _panCtrl.text.trim().toUpperCase();
        if (pan.isNotEmpty && !_panRe.hasMatch(pan)) {
          return 'PAN format looks wrong (10 chars).';
        }
        return null;
      case 3:
        if (_adminUsernameCtrl.text.trim().length < 3) {
          return 'Admin username must be at least 3 characters.';
        }
        if (!_emailRe.hasMatch(_adminEmailCtrl.text.trim())) {
          return 'Enter a valid admin email.';
        }
        if (_adminFirstNameCtrl.text.trim().isEmpty) {
          return 'Admin first name is required.';
        }
        if (_passwordCtrl.text.length < 8) {
          return 'Password must be at least 8 characters.';
        }
        if (_passwordCtrl.text != _confirmCtrl.text) {
          return 'Passwords do not match.';
        }
        return null;
      default:
        return null;
    }
  }

  // ════════════════════════════════════════════════════════════════
  //  Submit  (UNCHANGED)
  // ════════════════════════════════════════════════════════════════
  void _submit() {
    final req = RegisterRequest(
      companyName: _companyNameCtrl.text.trim(),
      legalName: _nullIfEmpty(_legalNameCtrl.text),
      tenantType: _tenantType,
      domain: _domainCtrl.text.trim().toLowerCase(),
      customDomain: _nullIfEmpty(_customDomainCtrl.text),
      contactPerson: _contactPersonCtrl.text.trim(),
      contactEmail: _contactEmailCtrl.text.trim(),
      contactMobile: _contactMobileCtrl.text.trim(),
      addressLine: _nullIfEmpty(_addressLineCtrl.text),
      city: _nullIfEmpty(_cityCtrl.text),
      state: _nullIfEmpty(_stateCtrl.text),
      country: _nullIfEmpty(_countryCtrl.text) ?? 'India',
      postalCode: _nullIfEmpty(_postalCodeCtrl.text),
      gstNumber: _nullIfEmpty(_gstCtrl.text.toUpperCase()),
      panNumber: _nullIfEmpty(_panCtrl.text.toUpperCase()),
      adminUsername: _adminUsernameCtrl.text.trim(),
      adminEmail: _adminEmailCtrl.text.trim(),
      adminMobile: _nullIfEmpty(_adminMobileCtrl.text),
      adminFirstName: _adminFirstNameCtrl.text.trim(),
      adminLastName: _nullIfEmpty(_adminLastNameCtrl.text),
      password: _passwordCtrl.text,
      headOfficeCode: 'HO',
      // headOfficeName: null,
      headOfficeName: 'HO',
    );
    context.read<AuthBloc>().add(AuthRegisterCompany(request: req));
  }

  String? _nullIfEmpty(String s) => s.trim().isEmpty ? null : s.trim();

  // ════════════════════════════════════════════════════════════════
  //  Aspire ERP design tokens (mirror :root CSS vars)
  // ════════════════════════════════════════════════════════════════
  static const _primary = Color(0xFF0F4C75); // --p
  static const _primary2 = Color(0xFF1B6CA8); // --p2
  static const _primary3 = Color(0xFF2E86C1); // --p3
  static const _primaryBg = Color(0xFFEBF5FB); // --p-bg
  static const _ink = Color(0xFF0A0E1A);
  static const _ink2 = Color(0xFF2D3348);
  static const _ink3 = Color(0xFF64748B);
  static const _ink4 = Color(0xFF94A3B8);
  static const _smoke = Color(0xFFF7F8FC);
  static const _line = Color(0xFFE4E8F0);
  static const _line2 = Color(0xFFCBD5E1);
  static const _jade = Color(0xFF0EA571);
  static const _jadeBg = Color(0xFFECFDF5);
  static const _fire = Color(0xFFEF4444);
  static const _sky = Color(0xFF3B82F6);
  static const _skyBg = Color(0xFFEFF6FF);
  static const _skyText = Color(0xFF1E40AF);
  static const double _kBreakpoint = 880;

  // ════════════════════════════════════════════════════════════════
  //  Build
  // ════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _smoke,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700));
          }
        },
        builder: (context, state) {
          if (state is AuthRegisterSuccess) {
            return _SuccessCard(state: state);
          }
          final isSubmitting = state is AuthLoading;
          return LayoutBuilder(
            builder: (ctx, c) {
              final wide = c.maxWidth >= _kBreakpoint;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wide) _buildLeftPanel(),
                  Expanded(child: _buildFormArea(isSubmitting)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  LEFT PANEL  (.auth-panel)
  // ════════════════════════════════════════════════════════════════
  Widget _buildLeftPanel() {
    return SizedBox(
      width: 420,
      child: ClipRect(
        child: Container(
          color: _primary,
          child: Stack(
            children: [
              Positioned(
                  top: -200,
                  right: -200,
                  child: _ringDeco(600, Colors.white.withOpacity(0.04), 1)),
              Positioned(
                  bottom: -140,
                  left: -140,
                  child: _ringDeco(440, Colors.white.withOpacity(0.04), 0.5)),
              Positioned.fill(child: CustomPaint(painter: _PanelGridPainter())),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.4, 0.4),
                      radius: 1.0,
                      colors: [Color(0x592E86C1), Color(0x002E86C1)],
                    ),
                  ),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0.6, -0.6),
                      radius: 0.55,
                      colors: [Color(0x990F4C75), Color(0x000F4C75)],
                    ),
                  ),
                ),
              ),
              Positioned(
                  top: -120,
                  right: -120,
                  child: _ringDeco(400, Colors.white.withOpacity(0.07), 1.5)),
              Positioned(
                  bottom: -80,
                  left: -80,
                  child: _ringDeco(280, Colors.white.withOpacity(0.05), 1)),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 48, vertical: 44),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildBrandLogo(),
                    _buildHeadline(),
                    _buildPanelStats(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ringDeco(double d, Color c, double w) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c, width: w),
        ),
      );

  Widget _buildBrandLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border:
                Border.all(color: Colors.white.withOpacity(0.22), width: 1.5),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 16,
                  offset: Offset(0, 4)),
            ],
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.home_outlined, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 14),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Aspire ERP',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    height: 1.0)),
            SizedBox(height: 3),
            Text('SaaS Foundation v3.0',
                style: TextStyle(
                    color: Color(0x80FFFFFF),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 0.4)),
          ],
        ),
      ],
    );
  }

  Widget _buildHeadline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text.rich(
          TextSpan(
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.0,
              height: 1.15,
            ),
            children: [
              TextSpan(text: 'Built for\n'),
              TextSpan(
                  text: 'Education.\n',
                  style: TextStyle(color: Color(0x73FFFFFF))),
              TextSpan(text: 'Built to scale.'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: const Text(
            'One platform for every school process — admissions, fees, '
            'attendance, exams, HR and more. Multi-tenant, role-aware, '
            'enterprise-grade.',
            style: TextStyle(
              color: Color(0x8CFFFFFF),
              fontSize: 13,
              fontWeight: FontWeight.w300,
              height: 1.75,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPanelStats() {
    Widget statCard(String n, String l) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: Colors.white.withOpacity(0.10), width: 1),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(n,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.5)),
              const SizedBox(height: 3),
              Text(l,
                  style: const TextStyle(
                      color: Color(0x66FFFFFF),
                      fontSize: 9,
                      letterSpacing: 0.8)),
            ]),
          ),
        );
    return Row(children: [
      statCard('22', 'MODULES'),
      const SizedBox(width: 10),
      statCard('637', 'FEATURES'),
      const SizedBox(width: 10),
      statCard('17', 'ROLES'),
    ]);
  }

  // ════════════════════════════════════════════════════════════════
  //  FORM AREA  (.auth-form-area)
  // ════════════════════════════════════════════════════════════════
  Widget _buildFormArea(bool isSubmitting) {
    final canPop = Navigator.canPop(context);
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_primary, _primary3, Color(0x002E86C1)],
                stops: [0.0, 0.6, 1.0],
              ),
            ),
          ),
        ),
        LayoutBuilder(builder: (context, c) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Center(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 56, vertical: 48),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: _buildFormCard(isSubmitting),
                  ),
                ),
              ),
            ),
          );
        }),
        // Floating back arrow (preserves Navigator.pop affordance from old AppBar)
        if (canPop)
          Positioned(
            top: 16,
            left: 12,
            child: Material(
              color: Colors.transparent,
              child: IconButton(
                tooltip: 'Back',
                splashRadius: 20,
                icon: const Icon(Icons.arrow_back_rounded,
                    color: _primary, size: 22),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFormCard(bool isSubmitting) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildStepBar(),
        const SizedBox(height: 30),
        _buildFormHead(),
        const SizedBox(height: 22),
        IndexedStack(
          index: _step,
          sizing: StackFit.loose,
          children: [
            _stepInstitution(),
            _stepContact(),
            _stepAddress(),
            _stepAdmin(),
            _stepReview(),
          ],
        ),
        const SizedBox(height: 22),
        _buildNavRow(isSubmitting),
      ],
    );
  }

  // ── Step bar ────────────────────────────────────────────────────
  Widget _buildStepBar() {
    const stepDefs = [
      [Icons.business_outlined, 'Institution'],
      [Icons.contact_mail_outlined, 'Contact'],
      [Icons.location_on_outlined, 'Address'],
      [Icons.person_outline_rounded, 'Admin'],
      [Icons.checklist_rounded, 'Review'],
    ];
    return SizedBox(
      height: 64,
      child: Stack(
        children: [
          // Connector lines (drawn behind nodes)
          Positioned.fill(
            child: CustomPaint(
              painter: _StepBarPainter(
                totalSteps: 5,
                currentStep: _step,
                doneColor: _primary,
                pendingColor: _line,
                nodeRadius: 18,
              ),
            ),
          ),
          // Nodes + labels
          Row(
            children: List.generate(5, (i) {
              final isActive = _step == i;
              final isDone = _step > i;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: i < _step ? () => setState(() => _step = i) : null,
                  child: _buildStepNode(
                    index: i,
                    icon: stepDefs[i][0] as IconData,
                    label: stepDefs[i][1] as String,
                    isActive: isActive,
                    isDone: isDone,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStepNode({
    required int index,
    required IconData icon,
    required String label,
    required bool isActive,
    required bool isDone,
  }) {
    Color bgColor;
    Color borderColor;
    Color fgColor;
    if (isDone) {
      bgColor = _primary;
      borderColor = _primary;
      fgColor = Colors.white;
    } else if (isActive) {
      bgColor = Colors.white;
      borderColor = _primary;
      fgColor = _primary;
    } else {
      bgColor = Colors.white;
      borderColor = _line2;
      fgColor = _ink4;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          width: 36,
          height: 36,
          transform:
              isActive ? (Matrix4.identity()..scale(1.08)) : Matrix4.identity(),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: _primary.withOpacity(0.15),
                      blurRadius: 0,
                      spreadRadius: 4,
                    ),
                    const BoxShadow(
                      color: Color(0x330F4C75),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ]
                : const [
                    BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 8,
                        offset: Offset(0, 2)),
                  ],
          ),
          alignment: Alignment.center,
          child: isDone
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : isActive
                  ? Icon(icon, size: 16, color: fgColor)
                  : Text(
                      '${index + 1}',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: fgColor),
                    ),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 0.3,
            fontWeight:
                (isActive || isDone) ? FontWeight.w600 : FontWeight.w500,
            color: (isActive || isDone) ? _primary : _ink4,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ── Form head (title + subtitle per step) ──────────────────────
  Widget _buildFormHead() {
    String title, subtitle;
    Widget? subtitleTail; // for inline "Sign in here" link on step 0
    switch (_step) {
      case 0:
        title = 'Register your company';
        subtitle = 'Already registered? ';
        subtitleTail = MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go('/login'),
            child: const Text(
              'Sign in here',
              style: TextStyle(
                  fontSize: 13, color: _primary2, fontWeight: FontWeight.w500),
            ),
          ),
        );
        break;
      case 1:
        title = 'Contact details';
        subtitle = 'How should we reach the person managing this tenant?';
        break;
      case 2:
        title = 'Address & tax info';
        subtitle = 'Optional — used for invoicing and compliance.';
        break;
      case 3:
        title = 'Admin account';
        subtitle = 'This account gets ';
        subtitleTail = const Text('COMPANY_ADMIN',
            style: TextStyle(
                fontSize: 13,
                fontFamily: 'monospace',
                color: _primary,
                fontWeight: FontWeight.w700));
        break;
      case 4:
      default:
        title = 'Review & confirm';
        subtitle = 'Please verify your details before creating the tenant.';
        break;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: _ink,
              letterSpacing: -0.7,
              height: 1.2,
            )),
        const SizedBox(height: 6),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 13,
                    color: _ink3,
                    fontWeight: FontWeight.w300,
                    height: 1.6)),
            if (subtitleTail != null) subtitleTail,
            if (_step == 3)
              const Text(' role — full platform access.',
                  style: TextStyle(
                      fontSize: 13,
                      color: _ink3,
                      fontWeight: FontWeight.w300,
                      height: 1.6)),
          ],
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  Step content (return Widget — replaces former Step return type)
  // ════════════════════════════════════════════════════════════════

  Widget _stepInstitution() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _tf(_companyNameCtrl, 'Institution name *',
              hint: 'e.g. Horizon Public School',
              icon: Icons.business_outlined),
          _tf(_legalNameCtrl, 'Legal name (optional)',
              hint: 'Registered name on bank docs',
              icon: Icons.description_outlined),
          _twoCol(
            _dropdown<String>(
              label: 'Tenant type *',
              value: _tenantType,
              icon: Icons.category_outlined,
              items: const [
                DropdownMenuItem(value: 'SAAS', child: Text('SAAS (shared)')),
                DropdownMenuItem(
                    value: 'WHITE_LABEL', child: Text('White-label')),
                DropdownMenuItem(
                    value: 'ENTERPRISE', child: Text('Enterprise')),
              ],
              onChanged: (v) => setState(() => _tenantType = v ?? 'SAAS'),
            ),
            _tf(_domainCtrl, 'Subdomain *',
                hint: 'horizonacademy',
                helper: 'Becomes horizonacademy.aspire-erp.com',
                icon: Icons.link_rounded),
          ),
          _tf(_customDomainCtrl, 'Custom domain (optional)',
              hint: 'erp.horizonacademy.in', icon: Icons.dns_outlined),
        ],
      );

  Widget _stepContact() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _tf(_contactPersonCtrl, 'Contact person *',
              icon: Icons.person_outline_rounded),
          _twoCol(
            _tf(_contactEmailCtrl, 'Contact email *',
                keyboard: TextInputType.emailAddress,
                icon: Icons.mail_outline_rounded),
            _tf(_contactMobileCtrl, 'Contact mobile *',
                keyboard: TextInputType.phone,
                prefix: '+91 ',
                icon: Icons.phone_iphone_rounded,
                formatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ]),
          ),
        ],
      );

  Widget _stepAddress() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _tf(_addressLineCtrl, 'Address line',
              maxLines: 2, icon: Icons.location_on_outlined),
          _twoCol(
            _tf(_cityCtrl, 'City', icon: Icons.location_city_outlined),
            _tf(_stateCtrl, 'State', icon: Icons.map_outlined),
          ),
          _twoCol(
            _tf(_countryCtrl, 'Country', icon: Icons.public_outlined),
            _tf(_postalCodeCtrl, 'Postal code',
                keyboard: TextInputType.number,
                icon: Icons.local_post_office_outlined,
                formatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ]),
          ),
          _twoCol(
            _tf(_gstCtrl, 'GST number',
                hint: '15-char GSTIN',
                icon: Icons.receipt_long_outlined,
                formatters: [_upperCase]),
            _tf(_panCtrl, 'PAN number',
                hint: '10-char PAN',
                icon: Icons.badge_outlined,
                formatters: [_upperCase]),
          ),
        ],
      );

  Widget _stepAdmin() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _twoCol(
            _tf(_adminUsernameCtrl, 'Admin username *',
                helper: 'Used to sign in alongside email',
                icon: Icons.alternate_email_rounded),
            _tf(_adminEmailCtrl, 'Admin email *',
                keyboard: TextInputType.emailAddress,
                icon: Icons.mail_outline_rounded),
          ),
          _twoCol(
            _tf(_adminFirstNameCtrl, 'First name *',
                icon: Icons.person_outline_rounded),
            _tf(_adminLastNameCtrl, 'Last name',
                icon: Icons.person_outline_rounded),
          ),
          _tf(_adminMobileCtrl, 'Admin mobile',
              keyboard: TextInputType.phone,
              prefix: '+91 ',
              icon: Icons.phone_iphone_rounded,
              formatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ]),
          _twoCol(
            _tf(_passwordCtrl, 'Password *',
                obscure: !_showPw,
                icon: Icons.lock_outline_rounded,
                suffix: IconButton(
                  splashRadius: 18,
                  padding: EdgeInsets.zero,
                  icon: Icon(
                      _showPw
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                      color: _ink4),
                  onPressed: () => setState(() => _showPw = !_showPw),
                )),
            _tf(_confirmCtrl, 'Confirm password *',
                obscure: !_showPw, icon: Icons.lock_outline_rounded),
          ),
          // Password-strength visualisation (purely cosmetic — does NOT
          // change the existing min-8-chars validation in _validateSection).
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: AnimatedBuilder(
              animation: _passwordCtrl,
              builder: (ctx, _) {
                final s = _computePwStrength(_passwordCtrl.text);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                        children: List.generate(4, (i) {
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: i == 3 ? 0 : 4),
                          decoration: BoxDecoration(
                            color: i < s ? _strengthColor(s) : _line,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    })),
                    const SizedBox(height: 4),
                    Text(
                      _passwordCtrl.text.isEmpty
                          ? 'Enter a password'
                          : _strengthLabel(s),
                      style: TextStyle(
                          fontSize: 10,
                          color: _passwordCtrl.text.isEmpty
                              ? _ink4
                              : _strengthColor(s)),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _skyBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _sky.withOpacity(0.20), width: 1.5),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 15, color: _skyText),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Minimum 8 characters. Choose something strong — this '
                      'account becomes the COMPANY_ADMIN for the tenant.',
                      style: TextStyle(
                          fontSize: 12, color: _skyText, height: 1.65),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

  Widget _stepReview() {
    final initials = (_companyNameCtrl.text.trim().isEmpty
            ? 'CO'
            : _companyNameCtrl.text
                .trim()
                .split(RegExp(r'\s+'))
                .take(3)
                .map((w) => w.isNotEmpty ? w[0] : '')
                .join())
        .toUpperCase()
        .padRight(2, ' ')
        .substring(0, 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // confirm-card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _smoke,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _line, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // header
              Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(initials.trim(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _companyNameCtrl.text.trim().isEmpty
                            ? '—'
                            : _companyNameCtrl.text.trim(),
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _ink),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$_tenantType · '
                        '${_cityCtrl.text.trim().isEmpty ? "—" : _cityCtrl.text.trim()}, '
                        '${_stateCtrl.text.trim().isEmpty ? "—" : _stateCtrl.text.trim()}',
                        style: const TextStyle(fontSize: 11, color: _ink4),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: _primaryBg,
                    borderRadius: BorderRadius.circular(999),
                    border:
                        Border.all(color: _primary.withOpacity(0.25), width: 1),
                  ),
                  child: const Text('New Tenant',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _primary)),
                ),
              ]),
              const SizedBox(height: 14),
              const Divider(height: 1, color: _line),
              const SizedBox(height: 14),
              _kv('Institution', _companyNameCtrl.text),
              _kv('Tenant type', _tenantType),
              _kv('Domain', '${_domainCtrl.text}.aspire-erp.com'),
              if (_customDomainCtrl.text.trim().isNotEmpty)
                _kv('Custom domain', _customDomainCtrl.text),
              const Divider(height: 18, color: _line),
              _kv('Contact', _contactPersonCtrl.text),
              _kv('Email', _contactEmailCtrl.text),
              _kv('Mobile', '+91 ${_contactMobileCtrl.text}'),
              if (_cityCtrl.text.isNotEmpty || _stateCtrl.text.isNotEmpty) ...[
                const Divider(height: 18, color: _line),
                _kv('Location', '${_cityCtrl.text}, ${_stateCtrl.text}'),
                if (_gstCtrl.text.isNotEmpty)
                  _kv('GST', _gstCtrl.text.toUpperCase()),
                if (_panCtrl.text.isNotEmpty)
                  _kv('PAN', _panCtrl.text.toUpperCase()),
              ],
              const Divider(height: 18, color: _line),
              _kv(
                  'Admin',
                  '${_adminFirstNameCtrl.text} ${_adminLastNameCtrl.text}'
                      .trim()),
              _kv('Admin email', _adminEmailCtrl.text),
              _kv('Admin username', _adminUsernameCtrl.text),
              _kv('Role assigned', 'COMPANY_ADMIN', mono: true),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // info-box
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _skyBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _sky.withOpacity(0.20), width: 1.5),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 15, color: _skyText),
              SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style:
                        TextStyle(fontSize: 12, color: _skyText, height: 1.65),
                    children: [
                      TextSpan(text: 'Clicking '),
                      TextSpan(
                          text: 'Register Company',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      TextSpan(text: ' will atomically execute '),
                      TextSpan(
                          text: 'sp_RegisterCompany',
                          style:
                              TextStyle(fontFamily: 'monospace', fontSize: 11)),
                      TextSpan(
                          text: ' — creating the tenant, default institute, '
                              'and assigning Company Admin role. A unique '
                              'company code will be auto-generated.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  Nav row (next / back / submit)
  // ════════════════════════════════════════════════════════════════
  Widget _buildNavRow(bool isSubmitting) {
    final isLast = _step == 4;
    final canBack = _step > 0;

    void onContinue() {
      final err = _validateSection(_step);
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), behavior: SnackBarBehavior.floating),
        );
        return;
      }
      if (_step < 4) {
        setState(() => _step++);
      } else {
        _submit();
      }
    }

    void onBack() {
      if (_step > 0) setState(() => _step--);
    }

    final primary = _PrimaryButton(
      label: isLast ? 'Register Company' : 'Continue',
      icon: isLast ? Icons.add_business_rounded : Icons.arrow_forward_rounded,
      loading: isSubmitting && isLast,
      onPressed: isSubmitting ? null : onContinue,
    );

    final ghost = _GhostButton(
      label: 'Back',
      icon: Icons.arrow_back_rounded,
      onPressed: isSubmitting ? null : onBack,
    );

    if (!canBack) {
      return SizedBox(width: double.infinity, child: primary);
    }
    return Row(children: [
      Expanded(flex: 1, child: ghost),
      const SizedBox(width: 10),
      Expanded(flex: 2, child: primary),
    ]);
  }

  // ════════════════════════════════════════════════════════════════
  //  Field helpers — same call-site signatures, restyled visuals.
  //  The original `_tf` / `_dropdown` / `_twoCol` / `_kv` names are
  //  retained so the step builders above keep working unchanged.
  //  `_tf` / `_dropdown` only gain an optional `icon` parameter — a
  //  strictly additive change so any prior caller still compiles.
  // ════════════════════════════════════════════════════════════════

  Widget _tf(
    TextEditingController ctrl,
    String label, {
    String? hint,
    String? helper,
    bool obscure = false,
    int maxLines = 1,
    TextInputType keyboard = TextInputType.text,
    String? prefix,
    Widget? suffix,
    List<TextInputFormatter>? formatters,
    IconData? icon, // additive, defaults to null = no icon
  }) {
    // Detect required marker " *" at end of label for red asterisk styling.
    final required = label.trimRight().endsWith('*');
    final cleanLabel =
        required ? label.replaceAll(RegExp(r'\s*\*\s*$'), '') : label;

    final hasPhonePrefix = prefix != null && prefix.isNotEmpty;

    Widget field = TextField(
      controller: ctrl,
      keyboardType: keyboard,
      obscureText: obscure,
      maxLines: obscure ? 1 : maxLines,
      inputFormatters: formatters,
      style: const TextStyle(fontSize: 13, color: _ink),
      cursorColor: _primary,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _ink4, fontSize: 13),
        prefixIcon: hasPhonePrefix || icon == null
            ? null
            : Icon(icon, size: 16, color: _ink4),
        prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 0),
        suffixIcon: suffix == null
            ? null
            : Padding(padding: const EdgeInsets.only(right: 6), child: suffix),
        suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 0),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: hasPhonePrefix
              ? const BorderRadius.horizontal(right: Radius.circular(10))
              : BorderRadius.circular(10),
          borderSide: const BorderSide(color: _line, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: hasPhonePrefix
              ? const BorderRadius.horizontal(right: Radius.circular(10))
              : BorderRadius.circular(10),
          borderSide: const BorderSide(color: _primary2, width: 1.5),
        ),
      ),
    );

    // Render +91 / similar prefix as a separate joined box (matches HTML .phone-wrap).
    if (hasPhonePrefix) {
      field = IntrinsicHeight(
        // ⬅ FIX: bounds the Row's height so stretch works
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: _smoke,
                // Border on three sides only — the right side joins the input.
                border: Border(
                  top: BorderSide(color: _line, width: 1.5),
                  bottom: BorderSide(color: _line, width: 1.5),
                  left: BorderSide(color: _line, width: 1.5),
                ),
                borderRadius:
                    BorderRadius.horizontal(left: Radius.circular(10)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.phone_outlined, size: 14, color: _ink3),
                  const SizedBox(width: 5),
                  Text(prefix.trim(),
                      style: const TextStyle(
                          fontSize: 12, color: _ink3, fontFamily: 'monospace')),
                ],
              ),
            ),
            Expanded(child: field),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _fieldLabel(cleanLabel, required: required),
          const SizedBox(height: 7),
          field,
          if (helper != null)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(helper,
                  style: const TextStyle(fontSize: 11, color: _ink4)),
            ),
        ],
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    IconData? icon,
  }) {
    final required = label.trimRight().endsWith('*');
    final cleanLabel =
        required ? label.replaceAll(RegExp(r'\s*\*\s*$'), '') : label;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _fieldLabel(cleanLabel, required: required),
          const SizedBox(height: 7),
          DropdownButtonFormField<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            isDense: true,
            iconSize: 18,
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: _ink4, size: 18),
            style: const TextStyle(fontSize: 13, color: _ink),
            decoration: InputDecoration(
              prefixIcon:
                  icon == null ? null : Icon(icon, size: 16, color: _ink4),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 40, minHeight: 0),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _line, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _primary2, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text, {required bool required}) {
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 12,
          color: _ink2,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
        children: [
          TextSpan(text: text),
          if (required)
            const TextSpan(
                text: ' *', style: TextStyle(color: _fire, fontSize: 11)),
        ],
      ),
    );
  }

  /// Two side-by-side fields on wide viewports, stacked on narrow.
  Widget _twoCol(Widget left, Widget right) {
    return LayoutBuilder(builder: (ctx, c) {
      final wide = c.maxWidth >= 360;
      if (!wide) return Column(children: [left, right]);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      );
    });
  }

  /// Review row — key (small grey) + value (bold ink). `mono` for codes.
  Widget _kv(String k, String v, {bool mono = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child:
                  Text(k, style: const TextStyle(fontSize: 11, color: _ink4)),
            ),
            Expanded(
              child: Text(
                v.trim().isEmpty ? '—' : v,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: _ink,
                  fontFamily: mono ? 'monospace' : null,
                  letterSpacing: mono ? 0.5 : null,
                ),
              ),
            ),
          ],
        ),
      );

  // ── Password strength helpers (visual only) ────────────────────
  int _computePwStrength(String v) {
    if (v.isEmpty) return 0;
    int s = 0;
    if (v.length >= 8) s++;
    if (RegExp(r'[A-Z]').hasMatch(v)) s++;
    if (RegExp(r'[0-9]').hasMatch(v)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(v)) s++;
    return s;
  }

  Color _strengthColor(int s) {
    switch (s) {
      case 0:
      case 1:
        return _fire;
      case 2:
        return const Color(0xFFF59E0B);
      case 3:
        return _sky;
      case 4:
      default:
        return _jade;
    }
  }

  String _strengthLabel(int s) {
    switch (s) {
      case 0:
        return 'Very weak';
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
      default:
        return 'Strong';
    }
  }

  static final _upperCase = TextInputFormatter.withFunction(
      (oldValue, newValue) =>
          newValue.copyWith(text: newValue.text.toUpperCase()));
}

// ════════════════════════════════════════════════════════════════════
//  Panel + step-bar painters
// ════════════════════════════════════════════════════════════════════
class _PanelGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.025)
      ..strokeWidth = 1.0;
    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class _StepBarPainter extends CustomPainter {
  final int totalSteps;
  final int currentStep;
  final Color doneColor;
  final Color pendingColor;
  final double nodeRadius;

  _StepBarPainter({
    required this.totalSteps,
    required this.currentStep,
    required this.doneColor,
    required this.pendingColor,
    required this.nodeRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (totalSteps < 2) return;
    final segmentW = size.width / totalSteps;
    final y = nodeRadius; // line passes through the vertical centre of nodes
    final donePaint = Paint()
      ..color = doneColor
      ..strokeWidth = 2;
    final pendingPaint = Paint()
      ..color = pendingColor
      ..strokeWidth = 2;
    for (int i = 0; i < totalSteps - 1; i++) {
      final x1 = segmentW * (i + 0.5) + nodeRadius;
      final x2 = segmentW * (i + 1.5) - nodeRadius;
      canvas.drawLine(
        Offset(x1, y),
        Offset(x2, y),
        currentStep > i ? donePaint : pendingPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StepBarPainter o) =>
      o.currentStep != currentStep || o.totalSteps != totalSteps;
}

// ════════════════════════════════════════════════════════════════════
//  Brand buttons (primary / ghost)
// ════════════════════════════════════════════════════════════════════
class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool loading;
  final VoidCallback? onPressed;
  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: onPressed == null
            ? null
            : const [
                BoxShadow(
                    color: Color(0x470F4C75),
                    blurRadius: 32,
                    offset: Offset(0, 8)),
                BoxShadow(
                    color: Color(0x2E0F4C75),
                    blurRadius: 8,
                    offset: Offset(0, 2)),
              ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0F4C75),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF94A3B8),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        child: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label),
                  const SizedBox(width: 8),
                  Icon(icon, size: 16),
                ],
              ),
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  const _GhostButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF64748B),
        side: const BorderSide(color: Color(0xFFE4E8F0), width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════
//  Success card — re-styled to match HTML .success-screen
//  Still consumes AuthRegisterSuccess (companyCode / companyName /
//  adminEmail / message) — no model change.
// ════════════════════════════════════════════════════════════════════
class _SuccessCard extends StatelessWidget {
  final AuthRegisterSuccess state;
  const _SuccessCard({required this.state});

  static const _primary = Color(0xFF0F4C75);
  static const _primary2 = Color(0xFF1B6CA8);
  static const _primaryBg = Color(0xFFEBF5FB);
  static const _ink = Color(0xFF0A0E1A);
  static const _ink3 = Color(0xFF64748B);
  static const _ink4 = Color(0xFF94A3B8);
  static const _smoke = Color(0xFFF7F8FC);
  static const _line = Color(0xFFE4E8F0);
  static const _jade = Color(0xFF0EA571);
  static const _jadeBg = Color(0xFFECFDF5);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _smoke,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // success icon
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 500),
                  tween: Tween(begin: 0.0, end: 1.0),
                  curve: Curves.easeOutBack,
                  builder: (ctx, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: _jadeBg,
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: _jade.withOpacity(0.20), width: 2),
                    ),
                    alignment: Alignment.center,
                    child:
                        const Icon(Icons.check_rounded, size: 38, color: _jade),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Institution Registered!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                        letterSpacing: -0.5)),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                          fontSize: 13,
                          color: _ink3,
                          fontWeight: FontWeight.w300,
                          height: 1.6),
                      children: [
                        TextSpan(text: '${state.message} '),
                        const TextSpan(
                            text: 'Your tenant has been created and '),
                        const TextSpan(
                            text: 'sp_RegisterCompany',
                            style: TextStyle(
                                fontFamily: 'monospace', fontSize: 12)),
                        const TextSpan(
                            text: ' executed successfully. Your auto-generated '
                                'company code is:'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 22),
                // code pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: _primaryBg,
                    border: Border.all(
                        color: _primary.withOpacity(0.25), width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.business_outlined,
                          size: 16, color: _primary),
                      const SizedBox(width: 8),
                      Text(
                        state.companyCode,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _primary,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(4),
                        onTap: () {
                          Clipboard.setData(
                              ClipboardData(text: state.companyCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Copied company code'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(2),
                          child: Icon(Icons.copy_rounded,
                              size: 14, color: _primary2),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Save this code — you'll need it to sign in to your "
                  'workspace.',
                  style: TextStyle(fontSize: 12, color: _ink4, height: 1.55),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // info rows
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: _line, width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _row(context, 'Institution', state.companyName),
                      const Divider(height: 14, color: _line),
                      _row(context, 'Admin email', state.adminEmail),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: _PrimaryButton(
                    label: 'Proceed to Login',
                    icon: Icons.login_rounded,
                    onPressed: () => context.go('/login'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext ctx, String k, String v) {
    return Row(children: [
      SizedBox(
          width: 110,
          child: Text(k, style: const TextStyle(fontSize: 11, color: _ink4))),
      Expanded(
        child: Row(children: [
          Expanded(
              child: Text(v,
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: _ink))),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            splashRadius: 14,
            tooltip: 'Copy',
            icon: const Icon(Icons.copy_rounded, size: 14, color: _primary2),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: v));
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                    content: Text('Copied $k'),
                    duration: const Duration(seconds: 2)),
              );
            },
          ),
        ]),
      ),
    ]);
  }
}
