import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Shows the destination available from the current screen.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    required this.destinationLabel,
    required this.destinationIcon,
    required this.onDestinationSelected,
    super.key,
  });

  final String destinationLabel;
  final IconData destinationIcon;
  final VoidCallback onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ListTile(
              leading: Icon(destinationIcon, color: AppColors.menuIcon),
              title: Text(destinationLabel),
              onTap: () {
                Navigator.of(context).pop();
                onDestinationSelected();
              },
            ),
          ],
        ),
      ),
    );
  }
}
