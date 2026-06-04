// lib/features/admission/presentation/pages/admission_payment_page.dart
//
// Single-screen payment flow. Pulls the outstanding balance from the
// /admissions/{appId}/payments summary, lets the user pick a mode, then
// posts the payment. On success, routes to the receipt page.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/admission_bloc.dart';
import '../../data/models/admission_models.dart';

class AdmissionPaymentPage extends StatefulWidget {
  final int applicationId;
  const AdmissionPaymentPage({super.key, required this.applicationId});

  @override
  State<AdmissionPaymentPage> createState() => _AdmissionPaymentPageState();
}

class _AdmissionPaymentPageState extends State<AdmissionPaymentPage> {
  String _mode = 'UPI';
  final _amountCtrl = TextEditingController();
  final _txnCtrl    = TextEditingController();
  final _remarksCtrl = TextEditingController();
  bool _initialised = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdmissionBloc>().add(AdmissionSummaryRequested(widget.applicationId));
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _txnCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  void _initFromSummary(PaymentSummary s) {
    if (_initialised) return;
    _initialised = true;
    final fill = s.balance > 0 ? s.balance : (s.totalDue > 0 ? s.totalDue : 500.0);
    _amountCtrl.text = fill.toStringAsFixed(2);
  }

  void _submit() {
    final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (amt <= 0) {
      _toast('Enter a valid amount.');
      return;
    }
    final req = CreatePaymentRequest(
      amount:        amt,
      paymentMode:   _mode,
      gatewayTxnId:  _mode == 'CASH' ? null
                     : (_txnCtrl.text.trim().isEmpty
                          ? 'SIMUL-${DateTime.now().millisecondsSinceEpoch}'
                          : _txnCtrl.text.trim()),
      gatewayName:   _mode == 'CASH' ? null : 'SimulatedGateway',
      remarks:       _remarksCtrl.text.trim().isEmpty ? null : _remarksCtrl.text.trim(),
    );
    context.read<AdmissionBloc>().add(
          AdmissionPaymentSubmitted(widget.applicationId, req),
        );
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admission payment')),
      body: BlocConsumer<AdmissionBloc, AdmissionState>(
        listenWhen: (p, c) =>
            (p.errorMessage != c.errorMessage && c.errorMessage != null) ||
            p.status != c.status,
        listener: (context, s) {
          if (s.errorMessage != null && s.status == AdmissionStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.errorMessage!),
                  backgroundColor: Colors.red.shade600));
          }
          if (s.status == AdmissionStatus.paid && s.lastReceipt != null) {
            // Navigate to the receipt page
            context.pushReplacement('/admission/${widget.applicationId}/receipt/${s.lastReceipt!.receiptId}');
          }
          if (s.summary != null) _initFromSummary(s.summary!);
        },
        builder: (context, s) {
          if (s.status == AdmissionStatus.loading && s.summary == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final summary = s.summary;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (summary != null) _BalanceCard(summary: summary),
                const SizedBox(height: 18),
                const Text('Choose payment method',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _modePicker(),
                const SizedBox(height: 18),
                TextField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount (₹)',
                    border: OutlineInputBorder(),
                    prefixText: '₹ ',
                  ),
                ),
                if (_mode != 'CASH') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _txnCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Gateway txn ID (optional — auto-generated if empty)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _remarksCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Remarks',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: s.status == AdmissionStatus.paying ? null : _submit,
                  icon: s.status == AdmissionStatus.paying
                      ? const SizedBox(width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.payments_rounded),
                  label: Text(s.status == AdmissionStatus.paying
                      ? 'Processing…'
                      : 'Pay now'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 10),
                Text('Payments are simulated for the demo. No real money moves.',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    textAlign: TextAlign.center),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _modePicker() {
    const modes = <_ModeOpt>[
      _ModeOpt('UPI',        Icons.qr_code_2_rounded,         'UPI'),
      _ModeOpt('CARD',       Icons.credit_card_rounded,       'Card'),
      _ModeOpt('NETBANKING', Icons.account_balance_rounded,   'Net banking'),
      _ModeOpt('CASH',       Icons.payments_outlined,         'Cash'),
      _ModeOpt('CHEQUE',     Icons.assignment_outlined,       'Cheque'),
    ];
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: modes.map((m) {
        final sel = _mode == m.value;
        return ChoiceChip(
          label: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(m.icon, size: 16,
                color: sel ? Colors.white : Theme.of(context).colorScheme.primary),
            const SizedBox(width: 6),
            Text(m.label),
          ]),
          selected: sel,
          onSelected: (_) => setState(() => _mode = m.value),
        );
      }).toList(),
    );
  }
}

class _ModeOpt {
  final String value, label;
  final IconData icon;
  const _ModeOpt(this.value, this.icon, this.label);
}

class _BalanceCard extends StatelessWidget {
  final PaymentSummary summary;
  const _BalanceCard({required this.summary});

  Color _bgFor(String s) => switch (s) {
        'PAID'    => Colors.green.shade50,
        'PARTIAL' => Colors.amber.shade50,
        _         => Colors.blue.shade50,
      };
  Color _fgFor(String s) => switch (s) {
        'PAID'    => Colors.green.shade800,
        'PARTIAL' => Colors.amber.shade800,
        _         => Colors.blue.shade800,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: _bgFor(summary.status),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Balance', style: TextStyle(fontSize: 12)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(summary.status,
                      style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w600,
                        color: _fgFor(summary.status),
                      )),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('₹${summary.balance.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text('Paid ₹${summary.totalPaid.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 12)),
                ),
                Text('of ₹${summary.totalDue.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
            if (summary.receipts.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('${summary.receipts.length} receipt${summary.receipts.length == 1 ? "" : "s"}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
            ],
          ],
        ),
      ),
    );
  }
}
