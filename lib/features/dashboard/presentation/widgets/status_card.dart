import 'package:material_ui/material_ui.dart';

import '../../data/dashboard_model.dart';

/// Shows a compact status summary with an on-demand details sheet.
class StatusCard extends StatelessWidget {
  const StatusCard({required this.statuses, super.key});

  final StatusStatistics statuses;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Status statistics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => _StatusDetailsSheet(statuses: statuses),
              ),
              child: const Text('Show details'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lists the count for each order status in the details bottom sheet.
class _StatusDetailsSheet extends StatelessWidget {
  const _StatusDetailsSheet({required this.statuses});

  final StatusStatistics statuses;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, int)>[
      ('Pending', statuses.pending),
      ('Processing', statuses.processing),
      ('Shipped', statuses.shipped),
      ('Delivered', statuses.delivered),
      ('Returned', statuses.returned),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Status statistics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            for (final (label, count) in rows)
              ListTile(title: Text(label), trailing: Text('$count')),
          ],
        ),
      ),
    );
  }
}
