import 'package:material_ui/material_ui.dart';

/// Displays the invoice value and payment totals.
class FinanceStatsCard extends StatelessWidget {
  const FinanceStatsCard({
    required this.invoiceValue,
    required this.pendingInvoice,
    required this.paidInvoiceValue,
    required this.approvedInvoice,
    super.key,
  });

  final double invoiceValue;
  final double pendingInvoice;
  final double paidInvoiceValue;
  final double approvedInvoice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Finance statistics',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _FinanceMetricCard(label: 'Invoice value', amount: invoiceValue),
            _FinanceMetricCard(
              label: 'Pending invoice',
              amount: pendingInvoice,
            ),
            _FinanceMetricCard(
              label: 'Paid invoice value',
              amount: paidInvoiceValue,
            ),
            _FinanceMetricCard(
              label: 'Approved invoice',
              amount: approvedInvoice,
            ),
          ],
        ),
      ],
    );
  }
}

/// Formats one monetary total inside a summary card.
class _FinanceMetricCard extends StatelessWidget {
  const _FinanceMetricCard({required this.label, required this.amount});

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 156,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(
                _formatAmount(amount),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatAmount(num amount) {
  final roundedAmount = amount.round();
  final digits = roundedAmount.abs().toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return roundedAmount < 0 ? '-$formatted' : formatted;
}
