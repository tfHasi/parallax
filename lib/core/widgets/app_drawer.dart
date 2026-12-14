import 'package:material_ui/material_ui.dart';

import '../../features/orders/presentation/my_orders_page.dart';
import '../theme/app_colors.dart';

/// Provides the shared navigation drawer with the My Orders destination.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ListTile(
              leading: const Icon(
                Icons.receipt_long,
                color: AppColors.menuIcon,
              ),
              title: const Text('My Orders'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const MyOrdersPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
