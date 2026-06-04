// lib/features/enquiry/presentation/widgets/enquiry_success_card.dart
//
// Shown by EnquiryFormPage when EnquiryStatus.created.
// Displays the generated enquiry number plus next-step CTAs.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/enquiry_bloc.dart';
import '../../bloc/enquiry_event.dart';
import '../../data/models/enquiry_model.dart';

class EnquirySuccessCard extends StatelessWidget {
  final EnquiryModel enquiry;

  const EnquirySuccessCard({super.key, required this.enquiry});

  void _copyEnquiryNo(BuildContext context) {
    Clipboard.setData(ClipboardData(text: enquiry.enquiryNo));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${enquiry.enquiryNo}'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _viewDetails(BuildContext context) {
    context.push('/enquiry/${enquiry.id}');
  }

  void _createAnother(BuildContext context) {
    context.read<EnquiryBloc>().add(const EnquiryReset());
  }

  void _continueToApplication(BuildContext context) {
    // M3 will register this route. For now, surface a friendly message.
    final router = GoRouter.of(context);
    final hasApp = router.configuration.routes.any(
      (r) => r is GoRoute && r.path.startsWith('/application'),
    );
    if (hasApp) {
      context.push('/application/new?enquiryId=${enquiry.id}');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Application module ships in the next milestone (M3).'),
          duration: Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final dateFmt = '${enquiry.enquiryDate.day.toString().padLeft(2, '0')}'
        ' ${_monthName(enquiry.enquiryDate.month)} ${enquiry.enquiryDate.year}';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          elevation: 0,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.green.shade100, width: 1.5),
          ),
          color: Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Big check icon ──────────────────────────────────
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check_rounded,
                      size: 44, color: Colors.green.shade700),
                ),
                const SizedBox(height: 18),
                Text(
                  'Enquiry submitted',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.green.shade900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'A counsellor will reach out shortly. Save this number for your records.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.green.shade800,
                  ),
                ),
                const SizedBox(height: 24),

                // ── Enquiry number badge ────────────────────────────
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => _copyEnquiryNo(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.confirmation_number_outlined,
                              size: 20, color: Colors.green.shade700),
                          const SizedBox(width: 10),
                          Text(
                            enquiry.enquiryNo,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(Icons.copy_rounded,
                              size: 16, color: Colors.grey.shade500),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Summary rows ────────────────────────────────────
                _Row(label: 'Name',     value: enquiry.studentName),
                _Row(label: 'Mobile',   value: enquiry.mobile),
                if ((enquiry.email ?? '').isNotEmpty)
                  _Row(label: 'Email',  value: enquiry.email!),
                _Row(label: 'Course',   value: enquiry.courseName ?? '#${enquiry.courseId}'),
                _Row(label: 'Campus',   value: enquiry.campusName ?? '#${enquiry.campusId}'),
                _Row(label: 'Year',     value: enquiry.academicYearName ?? '#${enquiry.academicYearId}'),
                _Row(label: 'Date',     value: dateFmt),

                const SizedBox(height: 24),

                // ── Primary action ─────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _continueToApplication(context),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Continue to application'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // ── Secondary actions ──────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewDetails(context),
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: const Text('View details'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _createAnother(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('New enquiry'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _monthName(int m) {
    const names = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return (m >= 1 && m <= 12) ? names[m - 1] : '';
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
