import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';
import 'stat_item.dart';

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
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text('Finance Statistics', style: AppTextStyles.cardTitle),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatItem(
                    iconAsset: 'lib/assets/icons/tax.png',
                    iconSize: 45,
                    value: compactCount(invoiceValue),
                    label: 'Invoice value',
                    valueFontSize: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatItem(
                    iconAsset: 'lib/assets/icons/analytics.png',
                    iconSize: 45,
                    value: compactCount(pendingInvoice),
                    label: 'Pending Invoice',
                    valueFontSize: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatItem(
                    iconAsset: 'lib/assets/icons/coins.png',
                    iconSize: 45,
                    value: compactCount(paidInvoiceValue),
                    label: 'Paid Invoice value',
                    valueFontSize: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatItem(
                    iconAsset: 'lib/assets/icons/approval.png',
                    iconSize: 45,
                    value: compactCount(approvedInvoice),
                    label: 'Approved Invoice',
                    valueFontSize: 20,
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
