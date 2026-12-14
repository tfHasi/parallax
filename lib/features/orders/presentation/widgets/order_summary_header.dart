import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/order_model.dart';

/// Displays the order identifier and its primary summary values.
class OrderSummaryHeader extends StatelessWidget {
  const OrderSummaryHeader({required this.order, super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          'lib/assets/icons/invoice.png',
          width: 68,
          height: 68,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 111,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.summaryPill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.summaryOrderId,
                ),
              ),
              const SizedBox(height: 4),
              _SummaryLine('COD: Rs.${order.cod}'),
              const SizedBox(height: 4),
              _SummaryLine('Weight: ${order.weight}'),
              const SizedBox(height: 4),
              _SummaryLine('Created on: ${order.createdOn}'),
            ],
          ),
        ),
      ],
    );
  }
}

/// Renders one compact order summary value.
class _SummaryLine extends StatelessWidget {
  const _SummaryLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTextStyles.detailText);
  }
}
