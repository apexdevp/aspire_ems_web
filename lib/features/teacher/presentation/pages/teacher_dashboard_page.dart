// lib/features/teacher/presentation/pages/teacher_dashboard_page.dart
//
// Faculty / counsellor home screen. Loaded by anyone with a TEACHER /
// COUNSELLOR role claim — the route is otherwise just /teacher.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/teacher_bloc.dart';
import '../../data/models/teacher_dashboard_model.dart';

class TeacherDashboardPage extends StatefulWidget {
  const TeacherDashboardPage({super.key});

  @override
  State<TeacherDashboardPage> createState() => _TeacherDashboardPageState();
}

class _TeacherDashboardPageState extends State<TeacherDashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeacherBloc>().add(const TeacherDashboardRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My desk'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<TeacherBloc>().add(const TeacherRefreshed()),
          ),
          IconButton(
            tooltip: 'New enquiry',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/enquiry'),
          ),
        ],
      ),
      body: BlocConsumer<TeacherBloc, TeacherState>(
        listenWhen: (p, c) => p.errorMessage != c.errorMessage && c.errorMessage != null,
        listener: (context, s) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.errorMessage!), backgroundColor: Colors.red.shade600),
          );
        },
        builder: (context, s) {
          if (s.status == TeacherStatus.loading && s.dashboard == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.dashboard == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_off_rounded, size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(s.errorMessage ?? 'Could not load the dashboard.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<TeacherBloc>()
                          .add(const TeacherDashboardRequested()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          final d = s.dashboard!;
          return RefreshIndicator(
            onRefresh: () async {
              context.read<TeacherBloc>().add(const TeacherRefreshed());
              await Future.delayed(const Duration(milliseconds: 350));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _Hero(teacher: d.teacher),
                const SizedBox(height: 18),
                _Counters(c: d.counters),
                const SizedBox(height: 22),
                _SectionHeader(
                  title: 'Open enquiries',
                  subtitle: '${d.openEnquiries.length} assigned to you',
                  onSeeAll: d.openEnquiries.isEmpty
                      ? null
                      : () => context.push('/enquiry/list'),
                ),
                const SizedBox(height: 8),
                if (d.openEnquiries.isEmpty)
                  const _EmptyStrip(text: 'No open enquiries — well done!')
                else
                  ...d.openEnquiries.map((e) => _EnquiryRow(snippet: e)),
                const SizedBox(height: 22),
                _SectionHeader(
                  title: 'Pending application reviews',
                  subtitle: '${d.pendingReviews.length} awaiting your decision',
                  onSeeAll: d.pendingReviews.isEmpty
                      ? null
                      : () => context.push('/application/list'),
                ),
                const SizedBox(height: 8),
                if (d.pendingReviews.isEmpty)
                  const _EmptyStrip(text: 'Inbox clear.')
                else
                  ...d.pendingReviews.map((a) => _AppRow(snippet: a)),
                const SizedBox(height: 22),
                _SectionHeader(
                  title: 'Upcoming follow-ups',
                  subtitle: 'Next 14 days',
                ),
                const SizedBox(height: 8),
                if (d.dueFollowups.isEmpty)
                  const _EmptyStrip(text: 'No follow-ups scheduled.')
                else
                  ...d.dueFollowups.map((f) => _FollowupRow(snippet: f)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────
class _Hero extends StatelessWidget {
  final TeacherSummary teacher;
  const _Hero({required this.teacher});

  String _greet() {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : h < 17 ? 'Good afternoon' : 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final firstName = teacher.fullName.split(' ').first;
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${_greet()}, $firstName',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(teacher.email ?? '—',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              children: teacher.roles.map((r) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(r,
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w600,
                        letterSpacing: 0.3)),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Counters extends StatelessWidget {
  final TeacherCounters c;
  const _Counters({required this.c});

  @override
  Widget build(BuildContext context) {
    final items = <_Cell>[
      _Cell('Open enquiries',    c.openEnquiries.toString(),       Icons.help_outline_rounded,  Colors.blue),
      _Cell('Follow-ups (7d)',   c.followupsThisWeek.toString(),   Icons.chat_bubble_outline,   Colors.purple),
      _Cell('Apps to review',    c.pendingApplications.toString(), Icons.assignment_outlined,   Colors.amber),
      _Cell('Approved (30d)',    c.approvedThisMonth.toString(),   Icons.task_alt_rounded,      Colors.green),
      _Cell('Active students',   c.activeStudents.toString(),      Icons.school_outlined,       Colors.teal),
    ];
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.4,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      children: items.map((i) => _CounterCard(item: i)).toList(),
    );
  }
}

class _Cell {
  final String label, value;
  final IconData icon;
  final MaterialColor color;
  _Cell(this.label, this.value, this.icon, this.color);
}

class _CounterCard extends StatelessWidget {
  final _Cell item;
  const _CounterCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: item.color.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: item.color.shade100),
      ),
      child: Row(
        children: [
          Icon(item.icon, color: item.color.shade700, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.value,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: item.color.shade900)),
                Text(item.label,
                    style: TextStyle(
                        fontSize: 11, color: item.color.shade800),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String       title;
  final String?      subtitle;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, this.subtitle, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              if (subtitle != null)
                Text(subtitle!,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            ],
          ),
        ),
        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll, child: const Text('See all')),
      ],
    );
  }
}

class _EmptyStrip extends StatelessWidget {
  final String text;
  const _EmptyStrip({required this.text});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.inbox_outlined, color: Colors.grey.shade400),
            const SizedBox(width: 10),
            Text(text, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          ],
        ),
      );
}

class _EnquiryRow extends StatelessWidget {
  final EnquirySnippet snippet;
  const _EnquiryRow({required this.snippet});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        dense: true,
        title: Text(snippet.studentName,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(
          '${snippet.enquiryNo} · ${snippet.courseName ?? "—"}',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(snippet.enquiryStatus,
              style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade800)),
        ),
        onTap: () => context.push('/enquiry/${snippet.id}'),
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  final AppSnippet snippet;
  const _AppRow({required this.snippet});

  Color _bg(String s) => switch (s) {
        'SUBMITTED'    => Colors.blue.shade100,
        'UNDER_REVIEW' => Colors.indigo.shade100,
        'VERIFIED'     => Colors.purple.shade100,
        _              => Colors.grey.shade200,
      };
  Color _fg(String s) => switch (s) {
        'SUBMITTED'    => Colors.blue.shade800,
        'UNDER_REVIEW' => Colors.indigo.shade800,
        'VERIFIED'     => Colors.purple.shade800,
        _              => Colors.grey.shade800,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        dense: true,
        title: Text(snippet.studentName,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(
          '${snippet.applicationNo} · ${snippet.courseName ?? "—"}',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: _bg(snippet.applicationStatus),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(snippet.applicationStatus,
              style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: _fg(snippet.applicationStatus))),
        ),
        onTap: () => context.push('/application/${snippet.id}'),
      ),
    );
  }
}

class _FollowupRow extends StatelessWidget {
  final FollowupSnippet snippet;
  const _FollowupRow({required this.snippet});

  @override
  Widget build(BuildContext context) {
    final d = snippet.nextFollowupDate;
    final dateLabel = d == null
        ? '—'
        : '${d.day.toString().padLeft(2, "0")}/${d.month.toString().padLeft(2, "0")}/${d.year}';
    final isOverdue = d != null && d.isBefore(DateTime.now());
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        dense: true,
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: isOverdue ? Colors.red.shade50 : Colors.amber.shade50,
          child: Icon(Icons.event_note_rounded, size: 18,
              color: isOverdue ? Colors.red.shade700 : Colors.amber.shade800),
        ),
        title: Text(snippet.studentName,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
        subtitle: Text('${snippet.enquiryNo} · ${snippet.channel}',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        trailing: Text(dateLabel,
            style: TextStyle(
                fontSize: 11.5,
                color: isOverdue ? Colors.red.shade700 : Colors.grey.shade700,
                fontWeight: FontWeight.w600)),
        onTap: () => context.push('/enquiry/${snippet.enquiryId}'),
      ),
    );
  }
}
