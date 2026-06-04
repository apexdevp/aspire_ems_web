// lib/features/admission/presentation/pages/admission_receipt_page.dart
//
// Renders a paid receipt and offers a "View / Save PDF" button that
// opens the server's print-ready HTML in a new tab / external browser.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/admission_bloc.dart';
import '../../data/models/admission_models.dart';

class AdmissionReceiptPage extends StatefulWidget {
  final int applicationId;
  final int receiptId;
  const AdmissionReceiptPage({
    super.key,
    required this.applicationId,
    required this.receiptId,
  });

  @override
  State<AdmissionReceiptPage> createState() => _AdmissionReceiptPageState();
}

class _AdmissionReceiptPageState extends State<AdmissionReceiptPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Reload summary to surface this receipt
      context
          .read<AdmissionBloc>()
          .add(AdmissionSummaryRequested(widget.applicationId));
    });
  }

  PaymentItem? _findReceipt(AdmissionState s) {
    final r = s.summary?.receipts;
    if (r == null) return null;
    for (final x in r) {
      if (x.receiptId == widget.receiptId) return x;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment receipt'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Copy receipt URL',
            onPressed: () {
              final url = context
                  .read<AdmissionBloc>()
                  .receiptHtmlUrl(widget.receiptId);
              Clipboard.setData(ClipboardData(text: url));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Receipt URL copied to clipboard.')),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<AdmissionBloc, AdmissionState>(
        builder: (context, s) {
          final r = s.lastReceipt?.receiptId == widget.receiptId
              ? PaymentItem(
                  receiptId: s.lastReceipt!.receiptId,
                  receiptNo: s.lastReceipt!.receiptNo,
                  paymentDate: s.lastReceipt!.paymentDate,
                  amountPaid: s.lastReceipt!.amountPaid,
                  paymentMode: s.lastReceipt!.paymentMode,
                  gatewayTxnId: s.lastReceipt!.gatewayTxnId,
                )
              : _findReceipt(s);

          if (r == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _SuccessBanner(receiptNo: r.receiptNo),
              const SizedBox(height: 18),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('RECEIPT DETAILS',
                          style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey)),
                      const SizedBox(height: 12),
                      _row('Receipt No', r.receiptNo, monospace: true),
                      _row(
                          'Date',
                          '${r.paymentDate.day.toString().padLeft(2, '0')}/'
                              '${r.paymentDate.month.toString().padLeft(2, '0')}/'
                              '${r.paymentDate.year}'),
                      _row('Mode', r.paymentMode),
                      if ((r.gatewayTxnId ?? '').isNotEmpty)
                        _row('Txn ID', r.gatewayTxnId!, monospace: true),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Amount paid',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w500)),
                          ),
                          Text('₹${r.amountPaid.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.tonalIcon(
                onPressed: () {
                  // Print-ready HTML — the URL can be opened in a webview
                  // or via url_launcher. We just copy it for the demo.
                  final url = context
                      .read<AdmissionBloc>()
                      .receiptHtmlUrl(widget.receiptId);
                  Clipboard.setData(ClipboardData(text: url));
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(
                        'PDF URL copied — paste in a browser to print:\n$url'),
                    duration: const Duration(seconds: 6),
                  ));
                },
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Open print-ready PDF'),
              ),
              const SizedBox(height: 10),
              if (s.summary != null) _SummaryStrip(summary: s.summary!),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () =>
                    context.go('/application/${widget.applicationId}'),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back to application'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String k, String v, {bool monospace = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 96,
                child: Text(k,
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade600))),
            Expanded(
              child: Text(v,
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      fontFamily: monospace ? 'monospace' : null,
                      letterSpacing: monospace ? 0.5 : null)),
            ),
          ],
        ),
      );
}

class _SuccessBanner extends StatelessWidget {
  final String receiptNo;
  const _SuccessBanner({required this.receiptNo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        border: Border.all(color: Colors.green.shade100, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                color: Colors.green.shade100, shape: BoxShape.circle),
            child: Icon(Icons.check_rounded,
                size: 32, color: Colors.green.shade700),
          ),
          const SizedBox(height: 12),
          Text('Payment successful',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.green.shade900)),
          const SizedBox(height: 4),
          Text(receiptNo,
              style: TextStyle(
                  fontSize: 13,
                  color: Colors.green.shade800,
                  fontFamily: 'monospace',
                  letterSpacing: 0.6)),
        ],
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  final PaymentSummary summary;
  const _SummaryStrip({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          _cell('Paid', '₹${summary.totalPaid.toStringAsFixed(0)}'),
          _cell('Due', '₹${summary.totalDue.toStringAsFixed(0)}'),
          _cell('Balance', '₹${summary.balance.toStringAsFixed(0)}',
              emphasised: summary.balance > 0),
          _cell('Status', summary.status),
        ],
      ),
    );
  }

  Widget _cell(String k, String v, {bool emphasised = false}) => Expanded(
        child: Column(
          children: [
            Text(k, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 2),
            Text(v,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: emphasised ? Colors.red.shade700 : null)),
          ],
        ),
      );
}
