import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Shows the user icon beside their name and role.
class UserBadge extends StatelessWidget {
  const UserBadge({
    required this.userName,
    required this.userRole,
    this.size = 33,
    this.showBorder = true,
    super.key,
  });

  final String userName;
  final String userRole;
  final double size;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: showBorder
                ? Border.all(color: AppColors.avatarBorder, width: 2)
                : null,
          ),
          child: ClipOval(
            child: Image.asset('lib/assets/icons/user.png', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(userName, style: AppTextStyles.detailText),
              Text(userRole, style: AppTextStyles.detailText),
            ],
          ),
        ),
      ],
    );
  }
}
