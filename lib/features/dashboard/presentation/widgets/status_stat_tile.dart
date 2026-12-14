import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/status_stat_model.dart';

/// Displays one status statistic in collapsed or expanded form.
class StatusStatTile extends StatelessWidget {
  const StatusStatTile({
    required this.stat,
    required this.color,
    required this.icon,
    required this.isExpanded,
    required this.onToggle,
    super.key,
  });

  final StatusStat stat;
  final Color color;
  final IconData icon;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 8,
      child: isExpanded ? _buildExpanded() : _buildCollapsed(),
    );
  }

  Widget _buildCollapsed() {
    return GestureDetector(
      onTap: onToggle,
      child: SizedBox(
        height: 57,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: _buildHeader(showChevron: true),
        ),
      ),
    );
  }

  Widget _buildExpanded() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: SizedBox(height: 57, child: _buildHeader()),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Row(
            children: [
              Expanded(
                child: _StatValueBox(
                  backgroundColor: AppColors.statBoxLeft,
                  label: 'No of Orders',
                  asset: 'lib/assets/icons/purchase_order.png',
                  value: stat.orders.toString(),
                ),
              ),
              const SizedBox(width: 21),
              Expanded(
                child: _StatValueBox(
                  backgroundColor: AppColors.statBoxRight,
                  label: 'Delivery Charge',
                  asset: 'lib/assets/icons/money_exchange.png',
                  value: formatAmount(stat.deliveryCharge),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: SizedBox(
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: Text(
                    'Ratio : ${stat.ratio}%',
                    style: AppTextStyles.statusStatLabel,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 40,
                      height: 40,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: 'Collapse',
                    onPressed: onToggle,
                    icon: const Icon(
                      Icons.keyboard_arrow_up,
                      size: 24,
                      color: AppColors.statusStatText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildHeader({bool showChevron = false}) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: AppColors.white),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            stat.status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.statusStatLabel,
          ),
        ),
        if (showChevron)
          const Icon(
            Icons.keyboard_arrow_down,
            size: 24,
            color: AppColors.statusStatText,
          ),
      ],
    );
  }
}

/// Shows a labeled statistic and its corresponding image asset.
class _StatValueBox extends StatelessWidget {
  const _StatValueBox({
    required this.backgroundColor,
    required this.label,
    required this.asset,
    required this.value,
  });

  final Color backgroundColor;
  final String label;
  final String asset;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.statusStatLabel,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(asset, width: 50, height: 50, fit: BoxFit.contain),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.statusStatValue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
