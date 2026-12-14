import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';

/// Displays a dashboard statistic beside its matching icon.
class StatItem extends StatelessWidget {
  const StatItem({
    required this.iconAsset,
    required this.iconSize,
    required this.value,
    required this.label,
    required this.valueFontSize,
    super.key,
  });

  final String iconAsset;
  final double iconSize;
  final String value;
  final String label;
  final double valueFontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          iconAsset,
          width: iconSize,
          height: iconSize,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.statValue(fontSize: valueFontSize),
              ),
              Text(label, style: AppTextStyles.statLabel),
            ],
          ),
        ),
      ],
    );
  }
}
