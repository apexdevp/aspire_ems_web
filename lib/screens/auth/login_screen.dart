// lib/screens/auth/login_screen.dart
//
// UI re-skin to match the Aspire ERP HTML design (aspire-erp-v2_7.html).
// Business logic preserved verbatim:
//   • SnackBar message on Sign In click (login not yet wired).
//   • context.go('/register')   for "Register your company".
//   • context.push('/forgot-password') for "Forgot password?".
// Converted from StatelessWidget to StatefulWidget purely to support the
// new UI elements (tab switching, password show/hide, remember-me).

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ─── Aspire ERP design tokens (mirrors :root CSS vars) ──────────────
  static const _primary = Color(0xFF0F4C75); // --p
  static const _primary2 = Color(0xFF1B6CA8); // --p2
  static const _primary3 = Color(0xFF2E86C1); // --p3
  static const _primaryBg = Color(0xFFEBF5FB); // --p-bg
  static const _ink = Color(0xFF0A0E1A); // --ink
  static const _ink2 = Color(0xFF2D3348); // --ink2
  static const _ink3 = Color(0xFF64748B); // --ink3
  static const _ink4 = Color(0xFF94A3B8); // --ink4
  static const _smoke = Color(0xFFF7F8FC); // --smoke
  static const _line = Color(0xFFE4E8F0); // --line
  static const _line2 = Color(0xFFCBD5E1); // --line2
  static const _jade = Color(0xFF0EA571); // --jade
  static const _fire = Color(0xFFEF4444); // --fire

  static const double _kBreakpoint = 880;

  // ─── Local UI state (cosmetic only; not coupled to any bloc/api) ────
  final TextEditingController _adminUserCtrl = TextEditingController();
  final TextEditingController _adminPwCtrl = TextEditingController();
  final TextEditingController _facultyUserCtrl = TextEditingController();
  final TextEditingController _facultyPwCtrl = TextEditingController();
  int _tabIndex = 0; // 0 = Admin, 1 = Faculty
  bool _showAdminPw = false;
  bool _showFacultyPw = false;
  bool _rememberAdmin = true;
  bool _rememberFaculty = true;

  late final TapGestureRecognizer _registerRecognizer = TapGestureRecognizer()
    ..onTap = () => context.go('/register');

  @override
  void dispose() {
    _adminUserCtrl.dispose();
    _adminPwCtrl.dispose();
    _facultyUserCtrl.dispose();
    _facultyPwCtrl.dispose();
    _registerRecognizer.dispose();
    super.dispose();
  }

  // Preserved behaviour from the original screen.
  void _onSignInPressed() {
    // TODO: wire to SessionBloc login event.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Login form not yet wired — register a tenant first to test the API.'),
      ),
    );
  }

  // SSO buttons reuse the same "not wired" SnackBar.
  void _onSsoPressed() => _onSignInPressed();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _smoke,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= _kBreakpoint;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide) _buildLeftPanel(),
              Expanded(child: _buildFormArea()),
            ],
          );
        },
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════
  // LEFT PANEL  (.auth-panel)
  // ═════════════════════════════════════════════════════════════════════
  Widget _buildLeftPanel() {
    return SizedBox(
      width: 420,
      child: ClipRect(
        child: Container(
          color: _primary,
          child: Stack(
            children: [
              // Decorative rings far back (panel-ring2 / panel-ring3)
              Positioned(
                top: -200,
                right: -200,
                child: _ringDeco(600, Colors.white.withOpacity(0.04), 1),
              ),
              Positioned(
                bottom: -140,
                left: -140,
                child: _ringDeco(440, Colors.white.withOpacity(0.04), 0.5),
              ),
              // 40×40 grid overlay
              Positioned.fill(
                child: CustomPaint(painter: _PanelGridPainter()),
              ),
              // Radial gradient ambient lights (panel-gradient)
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
              // Foreground rings (auth-panel::before / ::after)
              Positioned(
                top: -120,
                right: -120,
                child: _ringDeco(400, Colors.white.withOpacity(0.07), 1.5),
              ),
              Positioned(
                bottom: -80,
                left: -80,
                child: _ringDeco(280, Colors.white.withOpacity(0.05), 1),
              ),
              // Content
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

  Widget _ringDeco(double diameter, Color color, double width) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: width),
      ),
    );
  }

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
            Text(
              'Aspire ERP',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                height: 1.0,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'SaaS Foundation v3.0',
              style: TextStyle(
                color: Color(0x80FFFFFF),
                fontSize: 10.5,
                fontWeight: FontWeight.w300,
                letterSpacing: 0.4,
              ),
            ),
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
              TextSpan(text: 'Sign in to\n'),
              TextSpan(
                text: 'Aspire ERP',
                style: TextStyle(color: Color(0x73FFFFFF)), // 0.45 white
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: const Text(
            'Choose your login type — Admin or Faculty — and access your '
            'personalised school workspace securely.',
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  n,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l,
                  style: const TextStyle(
                    color: Color(0x66FFFFFF),
                    fontSize: 9,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        );
    return Row(
      children: [
        statCard('99.9%', 'UPTIME'),
        const SizedBox(width: 10),
        statCard('<1ms', 'AUTH'),
        const SizedBox(width: 10),
        statCard('AES', 'ENCRYPTED'),
      ],
    );
  }

  // ═════════════════════════════════════════════════════════════════════
  // RIGHT FORM AREA  (.auth-form-area + .form-card)
  // ═════════════════════════════════════════════════════════════════════
  Widget _buildFormArea() {
    return Stack(
      children: [
        // Top gradient stripe (.auth-form-area::before)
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
        LayoutBuilder(
          builder: (context, c) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 56, vertical: 48),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: _buildFormCard(),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    final isAdmin = _tabIndex == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // form-head
        const Text(
          'Welcome back',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: _ink,
            letterSpacing: -0.7,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sign in to your Aspire ERP workspace',
          style: TextStyle(
            fontSize: 13,
            color: _ink3,
            fontWeight: FontWeight.w300,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 28),
        // login-tabs
        _buildTabs(),
        const SizedBox(height: 22),
        // role badge
        _buildRoleBadge(isAdmin: isAdmin),
        const SizedBox(height: 18),
        // form fields
        ..._buildLoginFormFields(isAdmin: isAdmin),
        const SizedBox(height: 22),
        // divider
        _buildDivider('or sign in with'),
        const SizedBox(height: 22),
        // SSO
        _buildSsoRow(),
        const SizedBox(height: 20),
        // security footer
        _buildSecurityFooter(),
        const SizedBox(height: 14),
        // register link
        _buildRegisterLink(),
      ],
    );
  }

  Widget _buildTabs() {
    Widget tab(int i, IconData ic, String label) {
      final active = _tabIndex == i;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _tabIndex = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: active ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              boxShadow: active
                  ? const [
                      BoxShadow(
                        color: Color(0x1F0F4C75),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                      BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(ic, size: 16, color: active ? _primary : _ink3),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: active ? _primary : _ink3,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _smoke,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _line, width: 1.5),
      ),
      child: Row(
        children: [
          tab(0, Icons.verified_user_outlined, 'Admin Login'),
          tab(1, Icons.cast_for_education_outlined, 'Faculty Login'),
        ],
      ),
    );
  }

  Widget _buildRoleBadge({required bool isAdmin}) {
    final color = isAdmin ? _primary2 : _jade;
    final bg = isAdmin ? _primaryBg : const Color(0xFFEAFBF3);
    final borderC =
        isAdmin ? _primary.withOpacity(0.25) : _jade.withOpacity(0.22);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderC, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(
            isAdmin
                ? Icons.business_outlined
                : Icons.cast_for_education_outlined,
            size: 16,
            color: isAdmin ? _primary : _jade,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              isAdmin
                  ? 'Company Admin / Principal / Manager'
                  : 'Teacher / HOD / Counsellor / Staff',
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildLoginFormFields({required bool isAdmin}) {
    final userCtrl = isAdmin ? _adminUserCtrl : _facultyUserCtrl;
    final pwCtrl = isAdmin ? _adminPwCtrl : _facultyPwCtrl;
    final showPw = isAdmin ? _showAdminPw : _showFacultyPw;
    final remember = isAdmin ? _rememberAdmin : _rememberFaculty;

    return [
      // Email/Username field
      _buildFieldLabel(
        text: isAdmin ? 'Email or Username' : 'Employee ID or Email',
      ),
      _buildTextField(
        controller: userCtrl,
        hint: isAdmin
            ? 'admin@school.edu or priya.menon'
            : 'emp001 or john.doe@school.edu',
        icon: isAdmin ? Icons.person_outline_rounded : Icons.badge_outlined,
      ),
      const SizedBox(height: 16),
      // Password field (label + forgot-password link)
      _buildPasswordLabelRow(),
      _buildTextField(
        controller: pwCtrl,
        hint: 'Enter your password',
        icon: Icons.lock_outline_rounded,
        obscure: !showPw,
        suffix: _buildEyeButton(
          showPw: showPw,
          onTap: () => setState(() {
            if (isAdmin) {
              _showAdminPw = !_showAdminPw;
            } else {
              _showFacultyPw = !_showFacultyPw;
            }
          }),
        ),
      ),
      const SizedBox(height: 22),
      // Remember me checkbox
      _buildCheckRow(
        checked: remember,
        onChanged: (v) => setState(() {
          if (isAdmin) {
            _rememberAdmin = v ?? false;
          } else {
            _rememberFaculty = v ?? false;
          }
        }),
        label: 'Keep me signed in for 30 days',
      ),
      const SizedBox(height: 22),
      // Primary Sign-in button
      _buildPrimaryButton(
        label: isAdmin ? 'Sign In as Admin' : 'Sign In as Faculty',
        icon: Icons.login_rounded,
        onPressed: _onSignInPressed,
      ),
    ];
  }

  // ─── Reusable field helpers ────────────────────────────────────────
  Widget _buildFieldLabel({required String text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(
            fontSize: 12,
            color: _ink2,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.1,
          ),
          children: [
            TextSpan(text: text),
            const TextSpan(
              text: ' *',
              style: TextStyle(color: _fire, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordLabelRow() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text.rich(
            TextSpan(
              style: TextStyle(
                fontSize: 12,
                color: _ink2,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.1,
              ),
              children: [
                TextSpan(text: 'Password'),
                TextSpan(
                    text: ' *', style: TextStyle(color: _fire, fontSize: 11)),
              ],
            ),
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => context.push('/forgot-password'),
              child: const Text(
                'Forgot password?',
                style: TextStyle(
                  fontSize: 11,
                  color: _primary2,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(fontSize: 13, color: _ink),
      cursorColor: _primary,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _ink4, fontSize: 13),
        prefixIcon: Icon(icon, size: 16, color: _ink4),
        prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 0),
        suffixIcon: suffix,
        suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 0),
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
    );
  }

  Widget _buildEyeButton({required bool showPw, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 32, height: 32),
        splashRadius: 18,
        onPressed: onTap,
        icon: Icon(
          showPw ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 18,
          color: _ink4,
        ),
      ),
    );
  }

  Widget _buildCheckRow({
    required bool checked,
    required ValueChanged<bool?> onChanged,
    required String label,
  }) {
    return InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 18,
              height: 22,
              child: Checkbox(
                value: checked,
                onChanged: onChanged,
                activeColor: _primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                side: const BorderSide(color: _line2, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(width: 10),
            const Padding(
              padding: EdgeInsets.only(top: 3),
              child: Text(
                'Keep me signed in for 30 days',
                style: TextStyle(
                  fontSize: 12,
                  color: _ink3,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x470F4C75),
              blurRadius: 32,
              offset: Offset(0, 8),
            ),
            BoxShadow(
              color: Color(0x2E0F4C75),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            elevation: 0,
            shadowColor: Colors.transparent,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle:
                const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          icon: Icon(icon, size: 16),
          label: Text(label),
        ),
      ),
    );
  }

  Widget _buildDivider(String text) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: _line, thickness: 1, height: 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, color: _ink4),
          ),
        ),
        const Expanded(
          child: Divider(color: _line, thickness: 1, height: 1),
        ),
      ],
    );
  }

  Widget _buildSsoRow() {
    Widget ssoBtn({
      required Widget icon,
      required String label,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: _ink3,
            side: const BorderSide(color: _line, width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle:
                const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 8),
              Text(label),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        ssoBtn(
          icon: const _GoogleLogo(size: 16),
          label: 'Google SSO',
          onTap: _onSsoPressed,
        ),
        const SizedBox(width: 10),
        ssoBtn(
          icon: const _MicrosoftLogo(size: 16),
          label: 'Microsoft',
          onTap: _onSsoPressed,
        ),
      ],
    );
  }

  Widget _buildSecurityFooter() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.verified_user_outlined, size: 13, color: _jade),
        SizedBox(width: 6),
        Flexible(
          child: Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 12, color: _ink4),
              children: [
                TextSpan(text: 'Secured by RBAC · Permissions via '),
                TextSpan(
                  text: 'fn_HasPermission',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    color: _ink3,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterLink() {
    return Center(
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 12.5, color: _ink3),
          children: [
            const TextSpan(text: 'New school? '),
            TextSpan(
              text: 'Register your company',
              style: const TextStyle(
                color: _primary2,
                fontWeight: FontWeight.w600,
              ),
              recognizer: _registerRecognizer,
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Helpers: panel grid + brand logos drawn with CustomPaint
// (no third-party SVG package required)
// ════════════════════════════════════════════════════════════════════════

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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GoogleLogo extends StatelessWidget {
  final double size;
  const _GoogleLogo({this.size = 16});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  // Four standard Google brand colors.
  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cx = w / 2;
    final cy = w / 2;
    final rOuter = w * 0.48;
    final rInner = w * 0.30;

    // Draw the four colored arcs of the Google "G" ring.
    final arcRect = Rect.fromCircle(center: Offset(cx, cy), radius: rOuter);

    void arc(double startDeg, double sweepDeg, Color color) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = w * 0.18
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        arcRect.deflate(w * 0.09),
        startDeg * 3.1415926 / 180,
        sweepDeg * 3.1415926 / 180,
        false,
        paint,
      );
    }

    // Top-right blue, bottom-right green, bottom-left yellow, top-left red.
    arc(-90, 80, _blue); // top -> right
    arc(10, 90, _green); // right -> bottom
    arc(110, 95, _yellow); // bottom-left
    arc(205, 85, _red); // left -> top

    // Horizontal blue bar (the inside notch of the "G")
    final barPaint = Paint()..color = _blue;
    final barRect = Rect.fromLTWH(
      cx,
      cy - w * 0.085,
      w * 0.42,
      w * 0.17,
    );
    canvas.drawRect(barRect, barPaint);

    // Suppress unused (silence analyzer)
    rInner.toString();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MicrosoftLogo extends StatelessWidget {
  final double size;
  const _MicrosoftLogo({this.size = 16});

  @override
  Widget build(BuildContext context) {
    final tile = size * 0.45;
    final gap = size * 0.06;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned(
              left: 0, top: 0, child: _square(tile, const Color(0xFFF25022))),
          Positioned(
              right: 0, top: 0, child: _square(tile, const Color(0xFF7FBA00))),
          Positioned(
              left: 0,
              bottom: 0,
              child: _square(tile, const Color(0xFF00A4EF))),
          Positioned(
              right: 0,
              bottom: 0,
              child: _square(tile, const Color(0xFFFFB900))),
        ],
      ),
    );
  }

  Widget _square(double s, Color c) => Container(width: s, height: s, color: c);
}
