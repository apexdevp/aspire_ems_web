// lib/features/enquiry/presentation/pages/enquiry_form_page.dart
//
// The public / student-facing form for creating a new enquiry.
// Maps directly to the HTML stage-1 form: name, mobile, email,
// course, campus, academic year, source, remarks, consent.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/enquiry_bloc.dart';
import '../../bloc/enquiry_event.dart';
import '../../bloc/enquiry_state.dart';
import '../../data/models/enquiry_model.dart';
import '../widgets/enquiry_success_card.dart';

class EnquiryFormPage extends StatefulWidget {
  /// If provided, the page will POST to /enquiries/public?domain=...
  /// instead of the authenticated /enquiries endpoint.
  final String? publicDomain;

  const EnquiryFormPage({super.key, this.publicDomain});

  @override
  State<EnquiryFormPage> createState() => _EnquiryFormPageState();
}

class _EnquiryFormPageState extends State<EnquiryFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  int? _courseId;
  int? _campusId;
  int? _yearId;
  int? _sourceId;
  bool _consent = false;

  @override
  void initState() {
    super.initState();
    // Kick off lookups load
    context.read<EnquiryBloc>().add(
          EnquiryLookupsRequested(publicDomain: widget.publicDomain),
        );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  void _onSubmit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (!_consent) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please provide consent to be contacted.'),
      ));
      return;
    }
    final req = CreateEnquiryRequest(
      studentName: _nameCtrl.text.trim(),
      mobile: _mobileCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      courseId: _courseId!,
      campusId: _campusId!,
      academicYearId: _yearId!,
      sourceId: _sourceId!,
      remarks:
          _remarksCtrl.text.trim().isEmpty ? null : _remarksCtrl.text.trim(),
    );
    context.read<EnquiryBloc>().add(
          EnquirySubmitted(req, publicDomain: widget.publicDomain),
        );
  }

  String? _fieldErr(EnquiryFormState s, String key) {
    final errs = s.fieldErrors?[key];
    return (errs != null && errs.isNotEmpty) ? errs.first : null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EnquiryBloc, EnquiryFormState>(
      listener: (context, s) {
        if (s.status == EnquiryStatus.failure && s.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(s.errorMessage!),
            backgroundColor: Colors.red.shade700,
          ));
        }
      },
      builder: (context, s) {
        // Once created, swap the form for a success card.
        if (s.status == EnquiryStatus.created && s.selected != null) {
          return EnquirySuccessCard(enquiry: s.selected!);
        }

        if (s.status == EnquiryStatus.loadingLookups && !s.hasLookups) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!s.hasLookups) {
          return _ErrorRetry(
            message: s.errorMessage ?? 'Could not load form options.',
            onRetry: () => context.read<EnquiryBloc>().add(
                  EnquiryLookupsRequested(publicDomain: widget.publicDomain),
                ),
          );
        }

        final lk = s.lookups!;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Section(
                  number: '01',
                  title: 'Your details',
                  sub: "How we'll reach you",
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: _dec('Full name *',
                          icon: Icons.person_outline,
                          errorText: _fieldErr(s, 'studentName')),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Enter at least 2 characters'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                          child: TextFormField(
                        controller: _mobileCtrl,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10)
                        ],
                        decoration: _dec('Mobile *',
                            icon: Icons.phone_outlined,
                            hint: '9XXXXXXXXX',
                            errorText: _fieldErr(s, 'mobile')),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) {
                            return 'Enter a valid 10-digit mobile';
                          }
                          return null;
                        },
                      )),
                      const SizedBox(width: 12),
                      Expanded(
                          child: TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _dec('Email',
                            icon: Icons.mail_outline,
                            hint: 'you@example.com',
                            errorText: _fieldErr(s, 'email')),
                        validator: (v) {
                          if (v == null || v.isEmpty) return null;
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(v)) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      )),
                    ]),
                  ],
                ),
                const SizedBox(height: 18),
                _Section(
                  number: '02',
                  title: 'Interest details',
                  sub: 'Course, campus, academic year & source',
                  children: [
                    Row(children: [
                      Expanded(
                          child: _dropdown<int>(
                        label: 'Course *',
                        value: _courseId,
                        items: lk.courses,
                        errorText: _fieldErr(s, 'courseId'),
                        onChanged: (v) => setState(() => _courseId = v),
                      )),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _dropdown<int>(
                        label: 'Campus *',
                        value: _campusId,
                        items: lk.campuses,
                        errorText: _fieldErr(s, 'campusId'),
                        onChanged: (v) => setState(() => _campusId = v),
                      )),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                          child: _dropdown<int>(
                        label: 'Academic year *',
                        value: _yearId,
                        items: lk.academicYears,
                        errorText: _fieldErr(s, 'academicYearId'),
                        onChanged: (v) => setState(() => _yearId = v),
                      )),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _dropdown<int>(
                        label: 'How did you hear? *',
                        value: _sourceId,
                        items: lk.sources,
                        errorText: _fieldErr(s, 'sourceId'),
                        onChanged: (v) => setState(() => _sourceId = v),
                      )),
                    ]),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _remarksCtrl,
                      maxLines: 3,
                      decoration: _dec('Remarks (optional)', icon: Icons.notes),
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _consent,
                      onChanged: (v) => setState(() => _consent = v ?? false),
                      title: const Text(
                        'I consent to be contacted by Aspire about my enquiry.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed:
                      s.status == EnquiryStatus.submitting ? null : _onSubmit,
                  icon: s.status == EnquiryStatus.submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.send),
                  label: Text(s.status == EnquiryStatus.submitting
                      ? 'Submitting…'
                      : 'Submit & generate enquiry no.'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Decoration helper ──────────────────────────────────────────────
  InputDecoration _dec(String label,
          {IconData? icon, String? hint, String? errorText}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
        errorText: errorText,
        border: const OutlineInputBorder(),
        isDense: true,
      );

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<LookupItem> items,
    String? errorText,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      isExpanded: true,
      value: value,
      items: items
          .map((it) => DropdownMenuItem<T>(
                value: it.id as T,
                child: Text(it.name, overflow: TextOverflow.ellipsis),
              ))
          .toList(),
      onChanged: onChanged,
      decoration: _dec(label, errorText: errorText),
      validator: (v) => v == null ? 'Required' : null,
    );
  }
}

// ─── Local helpers (form sections, error widget) ─────────────────────
class _Section extends StatelessWidget {
  final String number, title, sub;
  final List<Widget> children;
  const _Section({
    required this.number,
    required this.title,
    required this.sub,
    required this.children,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              CircleAvatar(
                  radius: 16,
                  child: Text(number,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold))),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  Text(sub,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              )),
            ]),
            const Divider(height: 22),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorRetry({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
}
