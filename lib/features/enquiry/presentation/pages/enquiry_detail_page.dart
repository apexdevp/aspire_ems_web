// lib/features/enquiry/presentation/pages/enquiry_detail_page.dart
//
// Single-enquiry detail view with follow-up timeline.
// Routes:
//   /enquiry/:id
//
// Dispatches EnquiryDetailRequested(id) + EnquiryFollowupsRequested(id)
// on mount, EnquiryFollowupAdded(id, payload) when user submits the dialog.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/enquiry_bloc.dart';
import '../../bloc/enquiry_event.dart';
import '../../bloc/enquiry_state.dart';
import '../../data/models/enquiry_model.dart';

class EnquiryDetailPage extends StatefulWidget {
  final int enquiryId;
  const EnquiryDetailPage({super.key, required this.enquiryId});

  @override
  State<EnquiryDetailPage> createState() => _EnquiryDetailPageState();
}

class _EnquiryDetailPageState extends State<EnquiryDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<EnquiryBloc>();
      bloc.add(EnquiryDetailRequested(widget.enquiryId));
      bloc.add(EnquiryFollowupsRequested(widget.enquiryId));
    });
  }

  Future<void> _showAddFollowupSheet(BuildContext context, EnquiryFormState s) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddFollowupSheet(lookups: s.lookups),
    );
    if (result != null && mounted) {
      context.read<EnquiryBloc>().add(
            EnquiryFollowupAdded(widget.enquiryId, result),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enquiry details')),
      body: BlocConsumer<EnquiryBloc, EnquiryFormState>(
        listenWhen: (p, c) =>
            (p.errorMessage != c.errorMessage && c.errorMessage != null) ||
            (p.infoMessage  != c.infoMessage  && c.infoMessage  != null),
        listener: (context, s) {
          if (s.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(s.errorMessage!),
                backgroundColor: Colors.red.shade600,
              ),
            );
          } else if (s.infoMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(s.infoMessage!),
                backgroundColor: Colors.green.shade700,
              ),
            );
          }
        },
        builder: (context, s) {
          final enquiry = s.selected;
          if (s.status == EnquiryStatus.loadingDetail && enquiry == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (enquiry == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 10),
                  Text('Enquiry not found',
                      style: TextStyle(color: Colors.grey.shade700)),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              final bloc = context.read<EnquiryBloc>();
              bloc.add(EnquiryDetailRequested(widget.enquiryId));
              bloc.add(EnquiryFollowupsRequested(widget.enquiryId));
              await Future.delayed(const Duration(milliseconds: 300));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                _Header(enquiry: enquiry),
                const SizedBox(height: 20),
                _ContactCard(enquiry: enquiry),
                const SizedBox(height: 16),
                _AcademicCard(enquiry: enquiry),
                const SizedBox(height: 24),
                _FollowupsHeader(
                  count: s.followups.length,
                  onAdd: () => _showAddFollowupSheet(context, s),
                ),
                const SizedBox(height: 10),
                if (s.followups.isEmpty)
                  _emptyFollowups(context)
                else
                  ...s.followups.map((f) => _FollowupTile(f: f)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _emptyFollowups(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(Icons.chat_bubble_outline,
                size: 36, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            Text('No follow-ups recorded yet',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14)),
            const SizedBox(height: 4),
            Text('Add the first follow-up using the button above.',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          ],
        ),
      );
}

// ──────────────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final EnquiryModel enquiry;
  const _Header({required this.enquiry});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(enquiry.enquiryNo,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.8,
                  fontFamily: 'monospace',
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                )),
            const SizedBox(height: 4),
            Text(enquiry.studentName,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(enquiry.enquiryStatus,
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final EnquiryModel enquiry;
  const _ContactCard({required this.enquiry});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Contact',
      rows: [
        _kv('Mobile', enquiry.mobile),
        if ((enquiry.email ?? '').isNotEmpty) _kv('Email', enquiry.email!),
        _kv('Source', enquiry.sourceName ?? '#${enquiry.sourceId}'),
      ],
    );
  }
}

class _AcademicCard extends StatelessWidget {
  final EnquiryModel enquiry;
  const _AcademicCard({required this.enquiry});

  @override
  Widget build(BuildContext context) {
    final d = enquiry.enquiryDate;
    return _SectionCard(
      title: 'Academic interest',
      rows: [
        _kv('Course',  enquiry.courseName ?? '#${enquiry.courseId}'),
        _kv('Campus',  enquiry.campusName ?? '#${enquiry.campusId}'),
        _kv('Year',    enquiry.academicYearName ?? '#${enquiry.academicYearId}'),
        _kv('Enq. date',
            '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}'),
      ],
    );
  }
}

MapEntry<String, String> _kv(String k, String v) => MapEntry(k, v);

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

// ──────────────────────────────────────────────────────────────────────────
class _FollowupsHeader extends StatelessWidget {
  final int count;
  final VoidCallback onAdd;
  const _FollowupsHeader({required this.count, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Follow-ups',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              if (count > 0)
                Text('$count recorded',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
        ),
        FilledButton.tonalIcon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add'),
        ),
      ],
    );
  }
}

class _FollowupTile extends StatelessWidget {
  final FollowupModel f;
  const _FollowupTile({required this.f});

  IconData _channelIcon(String c) {
    switch (c.toUpperCase()) {
      case 'CALL':    return Icons.call_outlined;
      case 'SMS':     return Icons.sms_outlined;
      case 'EMAIL':   return Icons.email_outlined;
      case 'WHATSAPP':return Icons.message_outlined;
      case 'VISIT':   return Icons.business_outlined;
      default:        return Icons.chat_bubble_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = f.followupDate;
    final dateLabel =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}'
        ' ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.indigo.shade50,
            child: Icon(_channelIcon(f.channel),
                size: 18, color: Colors.indigo.shade400),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        f.stageName ?? 'Stage #${f.stageId}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                    ),
                    Text(dateLabel,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade600)),
                  ],
                ),
                if ((f.remarks ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(f.remarks!,
                      style: const TextStyle(fontSize: 13, height: 1.4)),
                ],
                if (f.nextFollowupDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Next: ${f.nextFollowupDate!.day.toString().padLeft(2, '0')}/'
                    '${f.nextFollowupDate!.month.toString().padLeft(2, '0')}/'
                    '${f.nextFollowupDate!.year}',
                    style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────
class _AddFollowupSheet extends StatefulWidget {
  final EnquiryLookups? lookups;
  const _AddFollowupSheet({this.lookups});

  @override
  State<_AddFollowupSheet> createState() => _AddFollowupSheetState();
}

class _AddFollowupSheetState extends State<_AddFollowupSheet> {
  final _formKey = GlobalKey<FormState>();
  final _remarksCtrl = TextEditingController();
  int? _stageId;
  String _channel = 'CALL';
  DateTime? _nextDate;

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickNextDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _nextDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_stageId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick a stage.')),
      );
      return;
    }
    Navigator.of(context).pop({
      'stageId':          _stageId,
      'channel':          _channel,
      'remarks':          _remarksCtrl.text.trim().isEmpty
                            ? null
                            : _remarksCtrl.text.trim(),
      'nextFollowupDate': _nextDate?.toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final stages = widget.lookups?.stages ?? const [];
    return Padding(
      padding: EdgeInsets.only(
        left: 16, right: 16, top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Add follow-up',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Stage
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                labelText: 'Stage *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              value: _stageId,
              items: stages
                  .map((s) => DropdownMenuItem<int>(
                        value: s.id,
                        child: Text(s.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _stageId = v),
              validator: (v) => v == null ? 'Stage is required' : null,
            ),
            const SizedBox(height: 12),
            // Channel
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Channel *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              value: _channel,
              items: const [
                DropdownMenuItem(value: 'CALL',     child: Text('Call')),
                DropdownMenuItem(value: 'SMS',      child: Text('SMS')),
                DropdownMenuItem(value: 'EMAIL',    child: Text('Email')),
                DropdownMenuItem(value: 'WHATSAPP', child: Text('WhatsApp')),
                DropdownMenuItem(value: 'VISIT',    child: Text('Visit')),
              ],
              onChanged: (v) => setState(() => _channel = v ?? 'CALL'),
            ),
            const SizedBox(height: 12),
            // Remarks
            TextFormField(
              controller: _remarksCtrl,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Remarks',
                hintText: 'Notes from this conversation…',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            // Next followup date
            InkWell(
              onTap: _pickNextDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Next follow-up date',
                  border: OutlineInputBorder(),
                  isDense: true,
                  suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                ),
                child: Text(
                  _nextDate == null
                      ? 'Not set'
                      : '${_nextDate!.day.toString().padLeft(2, '0')}/'
                        '${_nextDate!.month.toString().padLeft(2, '0')}/'
                        '${_nextDate!.year}',
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.send_rounded),
                label: const Text('Save follow-up'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
