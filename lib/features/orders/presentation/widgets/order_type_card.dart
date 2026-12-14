import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';

/// Shows one order type and its compact count as a tappable card.
class OrderTypeCard extends StatelessWidget {
  const OrderTypeCard({
    required this.label,
    required this.iconAsset,
    required this.count,
    required this.onTap,
    super.key,
  });

  final String label;
  final String iconAsset;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16);

    return AppCard(
      radius: 16,
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final iconSize = (constraints.maxWidth * 0.5)
                    .clamp(0.0, 54.0)
                    .toDouble();

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      iconAsset,
                      width: iconSize,
                      height: iconSize,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 4),
                    Text(compactCount(count), style: AppTextStyles.orderCount),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.orderLabel,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
