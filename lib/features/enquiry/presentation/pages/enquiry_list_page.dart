// lib/features/enquiry/presentation/pages/enquiry_list_page.dart
//
// Teacher / counsellor view: searchable, filterable, paged list of enquiries.
// Listens to EnquiryBloc state and dispatches EnquiryListRequested.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/enquiry_bloc.dart';
import '../../bloc/enquiry_event.dart';
import '../../bloc/enquiry_state.dart';
import '../../data/models/enquiry_model.dart';

class EnquiryListPage extends StatefulWidget {
  const EnquiryListPage({super.key});

  @override
  State<EnquiryListPage> createState() => _EnquiryListPageState();
}

class _EnquiryListPageState extends State<EnquiryListPage> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String? _statusFilter; // null = all

  @override
  void initState() {
    super.initState();
    // Kick off the initial list load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EnquiryBloc>().add(const EnquiryListRequested());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<EnquiryBloc>().add(EnquiryListRequested(
            search: value.trim().isEmpty ? null : value.trim(),
            status: _statusFilter,
            page: 1,
          ));
    });
  }

  void _onStatusChanged(String? newStatus) {
    setState(() => _statusFilter = newStatus);
    context.read<EnquiryBloc>().add(EnquiryListRequested(
          search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
          status: newStatus,
          page: 1,
        ));
  }

  void _goToPage(int newPage) {
    context.read<EnquiryBloc>().add(EnquiryListRequested(
          search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
          status: _statusFilter,
          page: newPage,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enquiries'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => context.read<EnquiryBloc>().add(EnquiryListRequested(
                  search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
                  status: _statusFilter,
                )),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/enquiry'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New enquiry'),
      ),
      body: BlocConsumer<EnquiryBloc, EnquiryFormState>(
        listenWhen: (p, c) => p.errorMessage != c.errorMessage && c.errorMessage != null,
        listener: (context, s) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.errorMessage!), backgroundColor: Colors.red.shade600),
          );
        },
        builder: (context, s) {
          return Column(
            children: [
              _Filters(
                searchCtrl: _searchCtrl,
                statusFilter: _statusFilter,
                onSearchChanged: _onSearchChanged,
                onStatusChanged: _onStatusChanged,
                total: s.total,
              ),
              Expanded(
                child: _buildList(s),
              ),
              if (s.totalPages > 1) _Paginator(
                page: s.page,
                totalPages: s.totalPages,
                onGoto: _goToPage,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(EnquiryFormState s) {
    if (s.status == EnquiryStatus.loadingList && s.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (s.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_outlined, size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text('No enquiries found',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
              const SizedBox(height: 4),
              Text('Try adjusting your filters or create a new enquiry.',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        context.read<EnquiryBloc>().add(EnquiryListRequested(
              search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
              status: _statusFilter,
              page: 1,
            ));
        // wait briefly so the indicator doesn't vanish instantly
        await Future.delayed(const Duration(milliseconds: 300));
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        itemCount: s.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) => _EnquiryTile(enquiry: s.items[i]),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────
class _Filters extends StatelessWidget {
  final TextEditingController searchCtrl;
  final String? statusFilter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onStatusChanged;
  final int total;

  const _Filters({
    required this.searchCtrl,
    required this.statusFilter,
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.total,
  });

  static const _statuses = <_StatusOpt>[
    _StatusOpt(null,         'All'),
    _StatusOpt('OPEN',       'Open'),
    _StatusOpt('CONTACTED',  'Contacted'),
    _StatusOpt('INTERESTED', 'Interested'),
    _StatusOpt('CONVERTED',  'Converted'),
    _StatusOpt('LOST',       'Lost'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchCtrl,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search name, mobile, email, enquiry no…',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              suffixIcon: searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        searchCtrl.clear();
                        onSearchChanged('');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _statuses.map((opt) {
                      final selected = statusFilter == opt.value;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(opt.label),
                          selected: selected,
                          onSelected: (_) => onStatusChanged(opt.value),
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$total result${total == 1 ? '' : 's'}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusOpt {
  final String? value;
  final String label;
  const _StatusOpt(this.value, this.label);
}

// ──────────────────────────────────────────────────────────────────────────
class _EnquiryTile extends StatelessWidget {
  final EnquiryModel enquiry;
  const _EnquiryTile({required this.enquiry});

  Color _statusColor(String s) {
    switch (s.toUpperCase()) {
      case 'OPEN':       return Colors.blue.shade100;
      case 'CONTACTED':  return Colors.purple.shade100;
      case 'INTERESTED': return Colors.teal.shade100;
      case 'CONVERTED':  return Colors.green.shade100;
      case 'LOST':       return Colors.red.shade100;
      default:           return Colors.grey.shade200;
    }
  }

  Color _statusTextColor(String s) {
    switch (s.toUpperCase()) {
      case 'OPEN':       return Colors.blue.shade800;
      case 'CONTACTED':  return Colors.purple.shade800;
      case 'INTERESTED': return Colors.teal.shade800;
      case 'CONVERTED':  return Colors.green.shade800;
      case 'LOST':       return Colors.red.shade800;
      default:           return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dt = enquiry.enquiryDate;
    final dateLabel = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/enquiry/${enquiry.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      enquiry.studentName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _statusColor(enquiry.enquiryStatus),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      enquiry.enquiryStatus,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _statusTextColor(enquiry.enquiryStatus),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                enquiry.enquiryNo,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                  fontFamily: 'monospace',
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.phone_outlined, size: 13, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(enquiry.mobile,
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 14),
                  Icon(Icons.calendar_today_outlined,
                      size: 13, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(dateLabel,
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
              if (enquiry.courseName != null || enquiry.campusName != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.school_outlined, size: 13, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        [
                          if (enquiry.courseName != null) enquiry.courseName!,
                          if (enquiry.campusName != null) enquiry.campusName!,
                        ].join(' · '),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              if (enquiry.followupCount > 0) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.chat_bubble_outline,
                        size: 13, color: Colors.indigo.shade400),
                    const SizedBox(width: 4),
                    Text(
                      '${enquiry.followupCount} follow-up${enquiry.followupCount == 1 ? '' : 's'}',
                      style: TextStyle(
                          fontSize: 11, color: Colors.indigo.shade600),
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

// ──────────────────────────────────────────────────────────────────────────
class _Paginator extends StatelessWidget {
  final int page;
  final int totalPages;
  final ValueChanged<int> onGoto;
  const _Paginator({
    required this.page,
    required this.totalPages,
    required this.onGoto,
  });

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
