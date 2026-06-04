// lib/features/application/presentation/widgets/application_success_card.dart
//
// Shown by ApplicationFormPage when ApplicationStatus.created.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/application_bloc.dart';
import '../../bloc/application_event.dart';
import '../../data/models/application_model.dart';

class ApplicationSuccessCard extends StatelessWidget {
  final ApplicationModel application;
  const ApplicationSuccessCard({super.key, required this.application});

  void _copyAppNo(BuildContext context) {
    Clipboard.setData(ClipboardData(text: application.applicationNo));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${application.applicationNo}'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check_rounded,
                      size: 44, color: Colors.green.shade700),
                ),
                const SizedBox(height: 18),
                Text('Application submitted',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.green.shade900,
                    )),
                const SizedBox(height: 4),
                Text(
                  'Save this number for your records. Pay the application fee next.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.green.shade800,
                  ),
                ),
                const SizedBox(height: 24),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => _copyAppNo(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.assignment_outlined,
                              size: 20, color: Colors.green.shade700),
                          const SizedBox(width: 10),
                          Text(application.applicationNo,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              )),
                          const SizedBox(width: 10),
                          Icon(Icons.copy_rounded,
                              size: 16, color: Colors.grey.shade500),
                        ],
                      ),
                    ),
                  ),
                ),
                if ((application.acknowledgementNo ?? '').isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Acknowledgement: ${application.acknowledgementNo}',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                ],
                const SizedBox(height: 20),
                _Row(label: 'Name',    value: application.studentName),
                _Row(label: 'Mobile',  value: application.mobile),
                if ((application.email ?? '').isNotEmpty)
                  _Row(label: 'Email', value: application.email!),
                _Row(label: 'Course',  value: application.courseName ?? '#${application.courseId}'),
                _Row(label: 'Year',    value: application.academicYearName ?? '#${application.academicYearId}'),
                _Row(label: 'Status',  value: application.applicationStatus),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.push('/application/${application.id}'),
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('View application'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/dashboard'),
                        icon: const Icon(Icons.home_outlined, size: 18),
                        label: const Text('Dashboard'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () {
                          context.read<ApplicationBloc>().add(const ApplicationReset());
                          context.pop();
                          context.push('/application/new');
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Another'),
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
            child: Text(label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                )),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
