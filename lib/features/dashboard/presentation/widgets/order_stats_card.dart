import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';
import 'stat_item.dart';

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
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text('Orders Statistics', style: AppTextStyles.cardTitle),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatItem(
                    iconAsset: 'lib/assets/icons/money_bag.png',
                    iconSize: 45,
                    value: compactCount(orderCount),
                    label: 'Orders Count',
                    valueFontSize: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatItem(
                    iconAsset: 'lib/assets/icons/money_exchange.png',
                    iconSize: 40,
                    value: compactCount(totalDeliveryCharge),
                    label: 'Total Delivery Charge',
                    valueFontSize: 24,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
