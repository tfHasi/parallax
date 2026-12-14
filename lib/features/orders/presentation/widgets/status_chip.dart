import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

const Map<String, ({Color background, Color foreground})> _statusColors = {
  'confirmed': (
    background: AppColors.confirmedChipBackground,
    foreground: AppColors.confirmedChipText,
  ),
  'cancelled': (
    background: AppColors.cancelledChipBackground,
    foreground: AppColors.cancelledChipText,
  ),
  'delivered': (
    background: AppColors.deliveredChipBackground,
    foreground: AppColors.deliveredChipText,
  ),
};

/// Displays an order status as a compact, color-coded chip.
class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors =
        _statusColors[status.trim().toLowerCase()] ??
        (
          background: AppColors.otherChipBackground,
          foreground: AppColors.otherChipText,
        );

    return Container(
      constraints: const BoxConstraints(minWidth: 92, minHeight: 22),
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          status,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.statusChip.copyWith(color: colors.foreground),
        ),
      ),
    );
  }
}
