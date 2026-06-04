// lib/features/application/presentation/pages/application_list_page.dart
//
// Paged, searchable, filterable list of applications.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/application_bloc.dart';
import '../../bloc/application_event.dart';
import '../../bloc/application_state.dart';
import '../../data/models/application_model.dart';

class ApplicationListPage extends StatefulWidget {
  const ApplicationListPage({super.key});
  @override
  State<ApplicationListPage> createState() => _ApplicationListPageState();
}

class _ApplicationListPageState extends State<ApplicationListPage> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApplicationBloc>().add(const ApplicationListRequested());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refresh({int page = 1}) {
    context.read<ApplicationBloc>().add(ApplicationListRequested(
          search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
          status: _statusFilter,
          page:   page,
        ));
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () { if (mounted) _refresh(); });
  }

  static const _statuses = <_StatusOpt>[
    _StatusOpt(null,         'All'),
    _StatusOpt('DRAFT',      'Draft'),
    _StatusOpt('SUBMITTED',  'Submitted'),
    _StatusOpt('UNDER_REVIEW','Under review'),
    _StatusOpt('VERIFIED',   'Verified'),
    _StatusOpt('APPROVED',   'Approved'),
    _StatusOpt('REJECTED',   'Rejected'),
    _StatusOpt('RESUBMIT',   'Resubmit'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Applications'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/application/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New application'),
      ),
      body: BlocConsumer<ApplicationBloc, ApplicationFormState>(
        listenWhen: (p, c) => p.errorMessage != c.errorMessage && c.errorMessage != null,
        listener: (context, s) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.errorMessage!), backgroundColor: Colors.red.shade600),
          );
        },
        builder: (context, s) {
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: 'Search name, mobile, application no…',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        isDense: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () { _searchCtrl.clear(); _refresh(); })
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: _statuses.map((opt) {
                          final selected = _statusFilter == opt.value;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(opt.label),
                              selected: selected,
                              onSelected: (_) {
                                setState(() => _statusFilter = opt.value);
                                _refresh();
                              },
                              visualDensity: VisualDensity.compact,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildList(s)),
              if (s.totalPages > 1)
                _Paginator(
                  page: s.page,
                  totalPages: s.totalPages,
                  onGoto: (p) => _refresh(page: p),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(ApplicationFormState s) {
    if (s.status == ApplicationStatus.loadingList && s.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (s.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.assignment_outlined,
                  size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text('No applications found',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
              const SizedBox(height: 4),
              Text('Try changing filters or create a new application.',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        _refresh();
        await Future.delayed(const Duration(milliseconds: 300));
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        itemCount: s.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) => _ApplicationTile(item: s.items[i]),
      ),
    );
  }
}

class _StatusOpt {
  final String? value;
  final String  label;
  const _StatusOpt(this.value, this.label);
}

class _ApplicationTile extends StatelessWidget {
  final ApplicationListItem item;
  const _ApplicationTile({required this.item});

  Color _bg(String s) {
    switch (s.toUpperCase()) {
      case 'DRAFT':        return Colors.grey.shade200;
      case 'SUBMITTED':    return Colors.blue.shade100;
      case 'UNDER_REVIEW': return Colors.indigo.shade100;
      case 'VERIFIED':     return Colors.purple.shade100;
      case 'APPROVED':     return Colors.green.shade100;
      case 'REJECTED':     return Colors.red.shade100;
      case 'RESUBMIT':     return Colors.orange.shade100;
      default:             return Colors.grey.shade200;
    }
  }
  Color _fg(String s) {
    switch (s.toUpperCase()) {
      case 'DRAFT':        return Colors.grey.shade800;
      case 'SUBMITTED':    return Colors.blue.shade800;
      case 'UNDER_REVIEW': return Colors.indigo.shade800;
      case 'VERIFIED':     return Colors.purple.shade800;
      case 'APPROVED':     return Colors.green.shade800;
      case 'REJECTED':     return Colors.red.shade800;
      case 'RESUBMIT':     return Colors.orange.shade800;
      default:             return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = item.applicationDate;
    final date = '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/application/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(item.studentName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15),
                        overflow: TextOverflow.ellipsis),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _bg(item.applicationStatus),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.applicationStatus,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _fg(item.applicationStatus),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(item.applicationNo,
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      fontFamily: 'monospace',
                      letterSpacing: 0.3)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.phone_outlined, size: 13, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(item.mobile, style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 14),
                  Icon(Icons.calendar_today_outlined,
                      size: 13, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(date, style: const TextStyle(fontSize: 12)),
                ],
              ),
              if (item.courseName != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.school_outlined, size: 13, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(item.courseName!,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Paginator extends StatelessWidget {
  final int page, totalPages;
  final ValueChanged<int> onGoto;
  const _Paginator({required this.page, required this.totalPages, required this.onGoto});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
          color: Theme.of(context).colorScheme.surface,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: page > 1 ? () => onGoto(page - 1) : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text('Page $page of $totalPages',
                style: const TextStyle(fontSize: 13)),
            IconButton(
              onPressed: page < totalPages ? () => onGoto(page + 1) : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
