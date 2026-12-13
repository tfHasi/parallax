import 'package:material_ui/material_ui.dart';

/// Displays the order count and total delivery charge.
class OrderStatsCard extends StatelessWidget {
  const OrderStatsCard({
    required this.orderCount,
    required this.totalDeliveryCharge,
    super.key,
  });

  final int orderCount;
  final double totalDeliveryCharge;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order statistics', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatisticCard(label: 'Order count', value: orderCount.toString()),
            _StatisticCard(
              label: 'Total delivery charge',
              value: _formatAmount(totalDeliveryCharge),
            ),
          ],
        ),
      ],
    );
  }
}

/// Gives one dashboard metric a compact summary-card layout.
class _StatisticCard extends StatelessWidget {
  const _StatisticCard({required this.label, required this.value});

  final String label;
  final String value;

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
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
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
