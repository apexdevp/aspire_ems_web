// lib/features/application/presentation/pages/application_detail_page.dart
//
// Full application detail with all sub-entities, status-change menu,
// and document list.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/application_bloc.dart';
import '../../bloc/application_event.dart';
import '../../bloc/application_state.dart';
import '../../data/models/application_model.dart';

class ApplicationDetailPage extends StatefulWidget {
  final int applicationId;
  const ApplicationDetailPage({super.key, required this.applicationId});

  @override
  State<ApplicationDetailPage> createState() => _ApplicationDetailPageState();
}

class _ApplicationDetailPageState extends State<ApplicationDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApplicationBloc>()
        ..add(ApplicationDetailRequested(widget.applicationId))
        ..add(ApplicationDocumentsRequested(widget.applicationId));
    });
  }

  Future<void> _showStatusMenu(ApplicationModel app) async {
    final current = app.applicationStatus;
    final transitions = _allowedTransitions[current] ?? const [];
    if (transitions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No further transitions from $current.')),
      );
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text('Change status', style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            ...transitions.map((s) => ListTile(
                  leading: Icon(_statusIcon(s)),
                  title: Text(s.replaceAll('_', ' ').toLowerCase()),
                  onTap: () => Navigator.of(context).pop(s),
                )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      context.read<ApplicationBloc>().add(
            ApplicationStatusChanged(app.id, picked),
          );
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'SUBMITTED':    return Icons.send_rounded;
      case 'UNDER_REVIEW': return Icons.search_rounded;
      case 'VERIFIED':     return Icons.task_alt_rounded;
      case 'APPROVED':     return Icons.check_circle_rounded;
      case 'REJECTED':     return Icons.cancel_rounded;
      case 'RESUBMIT':     return Icons.refresh_rounded;
      case 'WAITLISTED':   return Icons.hourglass_top_rounded;
      case 'CANCELLED':    return Icons.block_rounded;
      default:             return Icons.arrow_forward_rounded;
    }
  }

  static const Map<String, List<String>> _allowedTransitions = {
    'DRAFT':        ['SUBMITTED', 'CANCELLED'],
    'SUBMITTED':    ['UNDER_REVIEW', 'RESUBMIT', 'CANCELLED'],
    'UNDER_REVIEW': ['VERIFIED', 'RESUBMIT', 'REJECTED', 'CANCELLED'],
    'VERIFIED':    ['APPROVED', 'REJECTED', 'WAITLISTED'],
    'RESUBMIT':    ['SUBMITTED', 'CANCELLED'],
    'WAITLISTED':  ['APPROVED', 'REJECTED', 'CANCELLED'],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Application')),
      body: BlocConsumer<ApplicationBloc, ApplicationFormState>(
        listenWhen: (p, c) =>
            (p.errorMessage != c.errorMessage && c.errorMessage != null) ||
            (p.infoMessage  != c.infoMessage  && c.infoMessage  != null),
        listener: (context, s) {
          if (s.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.errorMessage!),
                  backgroundColor: Colors.red.shade600));
          } else if (s.infoMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.infoMessage!),
                  backgroundColor: Colors.green.shade700));
          }
        },
        builder: (context, s) {
          final app = s.selected;
          if (s.status == ApplicationStatus.loadingDetail && app == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (app == null) {
            return Center(child: Text(s.errorMessage ?? 'Not found.'));
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<ApplicationBloc>()
                ..add(ApplicationDetailRequested(widget.applicationId))
                ..add(ApplicationDocumentsRequested(widget.applicationId));
              await Future.delayed(const Duration(milliseconds: 300));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                _Header(app: app, onChangeStatus: () => _showStatusMenu(app)),
                const SizedBox(height: 20),
                _SectionCard(
                  title: 'Program',
                  rows: [
                    MapEntry('Course',  app.courseName ?? '#${app.courseId}'),
                    MapEntry('Campus',  app.campusName ?? '#${app.campusId ?? "—"}'),
                    MapEntry('Year',    app.academicYearName ?? '#${app.academicYearId}'),
                    MapEntry('Round',   app.roundName ?? '—'),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Contact',
                  rows: [
                    MapEntry('Name',   app.studentName),
                    MapEntry('Mobile', app.mobile),
                    if ((app.email ?? '').isNotEmpty) MapEntry('Email', app.email!),
                  ],
                ),
                if (app.personal != null) ...[
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Personal',
                    rows: [
                      MapEntry('DOB',
                        '${app.personal!.dob.day.toString().padLeft(2,'0')}/'
                        '${app.personal!.dob.month.toString().padLeft(2,'0')}/'
                        '${app.personal!.dob.year}'),
                      MapEntry('Gender',      app.personal!.gender),
                      MapEntry('Category',    app.personal!.category ?? '—'),
                      MapEntry('Nationality', app.personal!.nationality),
                      MapEntry('Domicile',    app.personal!.domicileState ?? '—'),
                    ],
                  ),
                ],
                if (app.academics.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Academic record',
                    rows: app.academics.expand((a) => [
                      MapEntry('Exam',       a.examName),
                      MapEntry('Board',      a.board ?? '—'),
                      MapEntry('Year',       a.passingYear.toString()),
                      MapEntry('Percent',    a.percentage?.toStringAsFixed(2) ?? '—'),
                      if (a.cetScore != null) MapEntry('CET', a.cetScore!.toStringAsFixed(2)),
                    ]).toList(),
                  ),
                ],
                if (app.guardians.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Guardian',
                    rows: app.guardians.expand((g) => [
                      MapEntry('Type',   g.guardianType),
                      MapEntry('Name',   g.name),
                      MapEntry('Mobile', g.mobile),
                      if (g.annualIncome != null)
                        MapEntry('Income', '₹${g.annualIncome!.toStringAsFixed(0)}'),
                    ]).toList(),
                  ),
                ],
                const SizedBox(height: 20),
                _DocumentsSection(docs: s.documents),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final ApplicationModel app;
  final VoidCallback onChangeStatus;
  const _Header({required this.app, required this.onChangeStatus});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(app.applicationNo,
                style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontFamily: 'monospace')),
            const SizedBox(height: 4),
            Text(app.studentName,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(app.applicationStatus,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w600)),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onChangeStatus,
                  icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                  label: const Text('Change'),
                ),
              ],
            ),
            if ((app.acknowledgementNo ?? '').isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Acknowledgement: ${app.acknowledgementNo}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<MapEntry<String, String>> rows;
  const _SectionCard({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(),
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...rows.map((r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 84,
                        child: Text(r.key,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade600)),
                      ),
                      Expanded(
                        child: Text(r.value,
                            style: const TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _DocumentsSection extends StatelessWidget {
  final List<ApplicationDocumentModel> docs;
  const _DocumentsSection({required this.docs});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Documents',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (docs.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Icon(Icons.upload_file_outlined,
                    size: 32, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                Text('No documents uploaded yet',
                    style: TextStyle(
                        color: Colors.grey.shade700, fontSize: 13)),
                const SizedBox(height: 2),
                Text('Document upload UI ships in M4.',
                    style: TextStyle(
                        color: Colors.grey.shade500, fontSize: 11)),
              ],
            ),
          )
        else
          ...docs.map((d) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.description_outlined,
                        size: 20, color: Colors.indigo.shade400),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.documentTypeName ?? d.documentTypeCode ?? 'Document',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13)),
                          Text(d.originalFilename,
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey.shade600),
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: d.verificationStatus == 'VERIFIED'
                            ? Colors.green.shade100
                            : Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(d.verificationStatus,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: d.verificationStatus == 'VERIFIED'
                                ? Colors.green.shade800
                                : Colors.amber.shade900,
                          )),
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}
