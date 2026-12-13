import 'package:material_ui/material_ui.dart';

const Map<String, Color> _statusColors = {
  'confirmed': Colors.green,
  'cancelled': Colors.red,
  'delivered': Colors.blue,
};

/// Displays an order status as a compact, color-coded chip.
class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = _statusColors[status.trim().toLowerCase()] ?? Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}
