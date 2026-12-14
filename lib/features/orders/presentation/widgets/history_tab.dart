import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/timeline_item.dart';
import '../../data/order_model.dart';
import 'user_badge.dart';

/// Displays order history as a scrollable timeline.
class HistoryTab extends StatelessWidget {
  const HistoryTab({required this.items, super.key});

  final List<HistoryItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const _EmptyHistory();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return TimelineItem(
          isLast: index == items.length - 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 112),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.status, style: AppTextStyles.detailText),
                const SizedBox(height: 4),
                Text(item.description, style: AppTextStyles.detailText),
                const SizedBox(height: 8),
                UserBadge(userName: item.userName, userRole: item.userRole),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Shows the empty state when no history entries are available.
class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Nothing here yet', style: AppTextStyles.emptyDialog),
    );
  }
}
