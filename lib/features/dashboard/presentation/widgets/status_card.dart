import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/dashboard_model.dart';

/// Shows a compact status summary with an on-demand details sheet.
class StatusCard extends StatelessWidget {
  const StatusCard({required this.statuses, super.key});

  final StatusStatistics statuses;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 16,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: SizedBox(
          height: 50,
          child: Row(
            children: [
              Image.asset(
                'lib/assets/icons/purchase_order.png',
                width: 50,
                height: 50,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Status Statistics',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.cardTitle,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => showModalBottomSheet<void>(
                          context: context,
                          builder: (_) =>
                              _StatusDetailsSheet(statuses: statuses),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.showDetails,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Show details',
                          style: AppTextStyles.showDetails,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
