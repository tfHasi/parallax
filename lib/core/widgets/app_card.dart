import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A white dashboard surface with the shared card shadow.
class AppCard extends StatelessWidget {
  const AppCard({required this.child, this.radius = 8, super.key});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            offset: Offset(0, 4),
            blurRadius: 4,
          ),
        ],
      ),
      child: child,
    );
  }
}
