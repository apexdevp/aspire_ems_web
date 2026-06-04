// lib/features/application/presentation/pages/application_form_page.dart
//
// Multi-section application form. Five steps mirroring the HTML demo:
//   1. Program & application  (round, year, course, campus)
//   2. Personal info          (dob, gender, category, nationality, domicile)
//   3. Academic record        (exam, board, year, percentage, cet)
//   4. Guardian               (type, name, mobile, income)
//   5. Review & submit
//
// Documents are uploaded later from the detail page (post-creation).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/application_bloc.dart';
import '../../bloc/application_event.dart';
import '../../bloc/application_state.dart';
import '../../data/models/application_model.dart';
import '../widgets/application_success_card.dart';

class ApplicationFormPage extends StatefulWidget {
  /// If launched with ?enquiryId=NN, the application is linked to that enquiry.
  final int? enquiryId;
  const ApplicationFormPage({super.key, this.enquiryId});

  @override
  State<ApplicationFormPage> createState() => _ApplicationFormPageState();
}

class _ApplicationFormPageState extends State<ApplicationFormPage> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // ── Step 1: Program & application ────────────────────────────────────
  int? _roundId, _academicYearId, _courseId, _campusId;

  // ── Step 2: Personal ────────────────────────────────────────────────
  final _nameCtrl   = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl  = TextEditingController();
  DateTime? _dob;
  String?   _gender;
  String?   _category;
  final _nationalityCtrl = TextEditingController(text: 'Indian');
  String?   _domicileState;

  // ── Step 3: Academic ────────────────────────────────────────────────
  final _examCtrl   = TextEditingController();
  final _boardCtrl  = TextEditingController();
  final _pyearCtrl  = TextEditingController();
  final _pctCtrl    = TextEditingController();
  final _cetCtrl    = TextEditingController();

  // ── Step 4: Guardian ────────────────────────────────────────────────
  String? _guardianType;
  final _gnameCtrl   = TextEditingController();
  final _gmobileCtrl = TextEditingController();
  final _gincCtrl    = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Reset any stale state, then load lookups
      final bloc = context.read<ApplicationBloc>();
      bloc.add(const ApplicationReset());
      bloc.add(const ApplicationLookupsRequested());
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _nationalityCtrl.dispose();
    _examCtrl.dispose();
    _boardCtrl.dispose();
    _pyearCtrl.dispose();
    _pctCtrl.dispose();
    _cetCtrl.dispose();
    _gnameCtrl.dispose();
    _gmobileCtrl.dispose();
    _gincCtrl.dispose();
    super.dispose();
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_academicYearId == null || _courseId == null) {
          _toast('Please choose an academic year and course.');
          return false;
        }
        return true;
      case 1:
        if (_nameCtrl.text.trim().isEmpty) { _toast('Name is required.'); return false; }
        if (_mobileCtrl.text.trim().length < 10) { _toast('Enter a 10-digit mobile.'); return false; }
        if (_emailCtrl.text.trim().isNotEmpty &&
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_emailCtrl.text.trim())) {
          _toast('Enter a valid email.'); return false;
        }
        if (_dob == null) { _toast('Date of birth is required.'); return false; }
        if (_gender == null) { _toast('Gender is required.'); return false; }
        return true;
      case 2:
        if (_examCtrl.text.trim().isEmpty) { _toast('Qualifying exam is required.'); return false; }
        final yr = int.tryParse(_pyearCtrl.text.trim());
        if (yr == null || yr < 1950 || yr > DateTime.now().year + 1) {
          _toast('Enter a valid passing year.'); return false;
        }
        return true;
      case 3:
        if (_guardianType == null) { _toast('Guardian type is required.'); return false; }
        if (_gnameCtrl.text.trim().isEmpty) { _toast('Guardian name is required.'); return false; }
        if (_gmobileCtrl.text.trim().length < 10) { _toast('Enter a 10-digit guardian mobile.'); return false; }
        return true;
      case 4:
        return true;
      default:
        return true;
    }
  }

  void _onStepContinue() {
    if (!_validateCurrentStep()) return;
    if (_currentStep < 4) {
      setState(() => _currentStep += 1);
    } else {
      _submit();
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    } else {
      context.pop();
    }
  }

  void _submit() {
    final personal = ApplicantPersonalModel(
      dob:            _dob!,
      gender:         _gender!,
      category:       _category,
      nationality:    _nationalityCtrl.text.trim().isEmpty ? 'Indian' : _nationalityCtrl.text.trim(),
      domicileState:  _domicileState,
      disabilityFlag: false,
    );
    final academic = ApplicantAcademicModel(
      examName:    _examCtrl.text.trim(),
      board:       _boardCtrl.text.trim().isEmpty ? null : _boardCtrl.text.trim(),
      passingYear: int.tryParse(_pyearCtrl.text.trim()) ?? DateTime.now().year,
      percentage:  double.tryParse(_pctCtrl.text.trim()),
      cetScore:    _cetCtrl.text.trim().isEmpty ? null : double.tryParse(_cetCtrl.text.trim()),
      isPrimary:   true,
    );
    final guardian = ApplicantGuardianModel(
      guardianType: _guardianType!,
      name:         _gnameCtrl.text.trim(),
      mobile:       _gmobileCtrl.text.trim(),
      annualIncome: _gincCtrl.text.trim().isEmpty ? null : double.tryParse(_gincCtrl.text.trim()),
      isPrimary:    true,
    );

    final req = CreateApplicationRequest(
      enquiryId:      widget.enquiryId,
      academicYearId: _academicYearId!,
      courseId:       _courseId!,
      campusId:       _campusId,
      roundId:        _roundId,
      studentName:    _nameCtrl.text.trim(),
      mobile:         _mobileCtrl.text.trim(),
      email:          _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      submit:         true,
      personal:       personal,
      academics:      [academic],
      guardians:      [guardian],
    );
    context.read<ApplicationBloc>().add(ApplicationSubmitted(req));
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New application'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocConsumer<ApplicationBloc, ApplicationFormState>(
        listenWhen: (p, c) =>
            (p.errorMessage != c.errorMessage && c.errorMessage != null) ||
            p.status != c.status,
        listener: (context, s) {
          if (s.errorMessage != null && s.status == ApplicationStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.errorMessage!), backgroundColor: Colors.red.shade600),
            );
          }
        },
        builder: (context, s) {
          if (s.status == ApplicationStatus.loadingLookups && !s.hasLookups) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.status == ApplicationStatus.created && s.selected != null) {
            return ApplicationSuccessCard(application: s.selected!);
          }
          if (s.lookups == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_off_rounded, size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(s.errorMessage ?? 'Could not load form options.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<ApplicationBloc>()
                          .add(const ApplicationLookupsRequested()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          return Form(
            key: _formKey,
            child: Stepper(
              currentStep: _currentStep,
              onStepContinue: _onStepContinue,
              onStepCancel:   _onStepCancel,
              onStepTapped:   (i) {
                if (i < _currentStep) setState(() => _currentStep = i);
              },
              controlsBuilder: (ctx, details) {
                final isLast      = _currentStep == 4;
                final isSubmitting = s.status == ApplicationStatus.submitting;
                return Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Row(
                    children: [
                      FilledButton.icon(
                        onPressed: isSubmitting ? null : details.onStepContinue,
                        icon: isSubmitting
                            ? const SizedBox(width: 16, height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Icon(isLast ? Icons.send_rounded : Icons.arrow_forward_rounded),
                        label: Text(isLast ? 'Submit' : 'Continue'),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: isSubmitting ? null : details.onStepCancel,
                        child: Text(_currentStep == 0 ? 'Cancel' : 'Back'),
                      ),
                    ],
                  ),
                );
              },
              steps: [
                _stepProgram(s.lookups!),
                _stepPersonal(s.lookups!),
                _stepAcademic(),
                _stepGuardian(s.lookups!),
                _stepReview(s.lookups!),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─── Step 1 ─────────────────────────────────────────────────────────
  Step _stepProgram(ApplicationLookups l) {
    return Step(
      title: const Text('Program & application'),
      isActive: _currentStep >= 0,
      state: _currentStep > 0 ? StepState.complete : StepState.indexed,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.enquiryId != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(children: [
                Icon(Icons.link_rounded, size: 16, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text('Linked to enquiry #${widget.enquiryId}',
                    style: TextStyle(fontSize: 12, color: Colors.blue.shade800)),
              ]),
            ),
          _dropdown<int>(
            label: 'Admission round',
            value: _roundId,
            items: l.rounds.map((r) => DropdownMenuItem(
                  value: r.id, child: Text(r.name))).toList(),
            onChanged: (v) => setState(() => _roundId = v),
          ),
          _dropdown<int>(
            label: 'Academic year *',
            value: _academicYearId,
            items: l.academicYears.map((y) => DropdownMenuItem(
                  value: y.id, child: Text(y.name))).toList(),
            onChanged: (v) => setState(() => _academicYearId = v),
          ),
          _dropdown<int>(
            label: 'Course / program *',
            value: _courseId,
            items: l.courses.map((c) => DropdownMenuItem(
                  value: c.id, child: Text(c.name))).toList(),
            onChanged: (v) => setState(() => _courseId = v),
          ),
          _dropdown<int>(
            label: 'Campus',
            value: _campusId,
            items: l.campuses.map((c) => DropdownMenuItem(
                  value: c.id, child: Text(c.name))).toList(),
            onChanged: (v) => setState(() => _campusId = v),
          ),
        ],
      ),
    );
  }

  // ─── Step 2 ─────────────────────────────────────────────────────────
  Step _stepPersonal(ApplicationLookups l) {
    return Step(
      title: const Text('Personal information'),
      isActive: _currentStep >= 1,
      state: _currentStep > 1 ? StepState.complete : StepState.indexed,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Full name *', border: OutlineInputBorder()),
            validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: const InputDecoration(
              labelText: 'Mobile *', prefixText: '+91 ', border: OutlineInputBorder()),
            validator: (v) => (v?.length ?? 0) < 10 ? 'Enter a 10-digit mobile' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email', border: OutlineInputBorder()),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
              return ok ? null : 'Enter a valid email';
            },
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: _dob ?? DateTime(now.year - 18, now.month, now.day),
                firstDate:   DateTime(now.year - 80),
                lastDate:    DateTime(now.year - 14),
              );
              if (picked != null) setState(() => _dob = picked);
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date of birth *',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
              ),
              child: Text(_dob == null
                  ? 'Not set'
                  : '${_dob!.day.toString().padLeft(2, '0')}/'
                    '${_dob!.month.toString().padLeft(2, '0')}/'
                    '${_dob!.year}'),
            ),
          ),
          const SizedBox(height: 12),
          _dropdown<String>(
            label: 'Gender *',
            value: _gender,
            items: const [
              DropdownMenuItem(value: 'Male',   child: Text('Male')),
              DropdownMenuItem(value: 'Female', child: Text('Female')),
              DropdownMenuItem(value: 'Other',  child: Text('Other')),
            ],
            onChanged: (v) => setState(() => _gender = v),
          ),
          _dropdown<String>(
            label: 'Category',
            value: _category,
            items: l.categories.isEmpty
                ? const ['General','OBC','SC','ST','EWS']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList()
                : l.categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _category = v),
          ),
          TextFormField(
            controller: _nationalityCtrl,
            decoration: const InputDecoration(
              labelText: 'Nationality', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          _dropdown<String>(
            label: 'Domicile state',
            value: _domicileState,
            items: l.states.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _domicileState = v),
          ),
        ],
      ),
    );
  }

  // ─── Step 3 ─────────────────────────────────────────────────────────
  Step _stepAcademic() {
    return Step(
      title: const Text('Academic record'),
      isActive: _currentStep >= 2,
      state: _currentStep > 2 ? StepState.complete : StepState.indexed,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _examCtrl,
            decoration: const InputDecoration(
              labelText: 'Qualifying exam *',
              hintText: 'e.g. HSC / 12th',
              border: OutlineInputBorder()),
            validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _boardCtrl,
            decoration: const InputDecoration(
              labelText: 'Board / university',
              hintText: 'e.g. CBSE',
              border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _pyearCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            decoration: const InputDecoration(
              labelText: 'Passing year *',
              border: OutlineInputBorder()),
            validator: (v) {
              final y = int.tryParse(v?.trim() ?? '');
              if (y == null) return 'Required';
              if (y < 1950 || y > DateTime.now().year + 1) return 'Invalid year';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _pctCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Percentage', hintText: '0–100',
              border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _cetCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Entrance score', hintText: 'CET / JEE / NEET',
              border: OutlineInputBorder()),
          ),
        ],
      ),
    );
  }

  // ─── Step 4 ─────────────────────────────────────────────────────────
  Step _stepGuardian(ApplicationLookups l) {
    return Step(
      title: const Text('Guardian details'),
      isActive: _currentStep >= 3,
      state: _currentStep > 3 ? StepState.complete : StepState.indexed,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _dropdown<String>(
            label: 'Guardian type *',
            value: _guardianType,
            items: (l.guardianTypes.isEmpty
                ? const ['Father','Mother','Local Guardian']
                : l.guardianTypes)
                .map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (v) => setState(() => _guardianType = v),
          ),
          TextFormField(
            controller: _gnameCtrl,
            decoration: const InputDecoration(
              labelText: 'Guardian name *', border: OutlineInputBorder()),
            validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _gmobileCtrl,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: const InputDecoration(
              labelText: 'Guardian mobile *', prefixText: '+91 ', border: OutlineInputBorder()),
            validator: (v) => (v?.length ?? 0) < 10 ? 'Enter a 10-digit mobile' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _gincCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Annual income (₹)',
              border: OutlineInputBorder()),
          ),
        ],
      ),
    );
  }

  // ─── Step 5 ─────────────────────────────────────────────────────────
  Step _stepReview(ApplicationLookups l) {
    String _name(int? id, List<LookupItem> items) =>
        id == null ? '—' : (items.firstWhere((x) => x.id == id,
            orElse: () => const LookupItem(id: 0, name: '—')).name);
    return Step(
      title: const Text('Review & submit'),
      isActive: _currentStep >= 4,
      content: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _kv('Year',     _name(_academicYearId, l.academicYears)),
            _kv('Course',   _name(_courseId, l.courses)),
            _kv('Campus',   _name(_campusId, l.campuses)),
            _kv('Round',    _name(_roundId,  l.rounds)),
            const Divider(height: 18),
            _kv('Name',     _nameCtrl.text),
            _kv('Mobile',   _mobileCtrl.text),
            if (_emailCtrl.text.isNotEmpty) _kv('Email',  _emailCtrl.text),
            _kv('DOB',      _dob == null ? '—'
                : '${_dob!.day.toString().padLeft(2,'0')}/'
                  '${_dob!.month.toString().padLeft(2,'0')}/${_dob!.year}'),
            _kv('Gender',   _gender ?? '—'),
            _kv('Category', _category ?? '—'),
            _kv('Domicile', _domicileState ?? '—'),
            const Divider(height: 18),
            _kv('Exam',     _examCtrl.text),
            _kv('Board',    _boardCtrl.text),
            _kv('Year',     _pyearCtrl.text),
            _kv('Percent',  _pctCtrl.text),
            const Divider(height: 18),
            _kv('Guardian', _guardianType ?? '—'),
            _kv('Name',     _gnameCtrl.text),
            _kv('Mobile',   _gmobileCtrl.text),
          ],
        ),
      ),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────
  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<T>(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        value: value,
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(k, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ),
          Expanded(
            child: Text(v.isEmpty ? '—' : v,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
