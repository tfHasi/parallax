import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/back_header.dart';
import '../../orders/presentation/my_orders_page.dart';
import '../bloc/status_stats_bloc.dart';
import '../bloc/status_stats_event.dart';
import '../bloc/status_stats_state.dart';
import 'widgets/status_stat_tile.dart';

/// Renders the complete status-statistics page.
class StatusStatisticsPage extends StatefulWidget {
  const StatusStatisticsPage({super.key});

  @override
  State<StatusStatisticsPage> createState() => _StatusStatisticsPageState();
}

/// Holds local accordion and See more presentation state.
class _StatusStatisticsPageState extends State<StatusStatisticsPage> {
  static const List<IconData> _statusIcons = [
    Icons.add,
    Icons.local_shipping_outlined,
    Icons.check,
    Icons.info_outline,
    Icons.add,
    Icons.inventory_2_outlined,
  ];

  int? _expandedIndex = 0;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const AppTopBar(title: ''),
      drawer: AppDrawer(
        destinationLabel: 'My Orders',
        destinationIcon: Icons.receipt_long,
        onDestinationSelected: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const MyOrdersPage())),
      ),
      body: Column(
        children: [
          const BackHeader(title: 'Status Statistics'),
          Expanded(
            child: BlocBuilder<StatusStatsBloc, StatusStatsState>(
              builder: (context, state) {
                return RefreshIndicator(
                  onRefresh: () => _refreshStatusStats(context),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 8,
                    ),
                    children: [
                      ..._buildContent(context, state),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          'Powered by curfox.lk',
                          style: AppTextStyles.footer,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context, StatusStatsState state) {
    if (state is StatusStatsLoaded) {
      if (state.stats.isEmpty) {
        return const [
          SizedBox(height: 300, child: Center(child: Text('No data'))),
        ];
      }

      final visibleCount = _showAll || state.stats.length <= 6
          ? state.stats.length
          : 6;
      final tiles = <Widget>[];
      for (var index = 0; index < visibleCount; index++) {
        tiles.add(
          StatusStatTile(
            stat: state.stats[index],
            color:
                AppColors.statusColors[index % AppColors.statusColors.length],
            icon: _statusIcons[index % _statusIcons.length],
            isExpanded: _expandedIndex == index,
            onToggle: () => _toggleTile(index),
          ),
        );
        if (index < visibleCount - 1) {
          tiles.add(const SizedBox(height: 8));
        }
      }

      if (state.stats.length > 6 && !_showAll) {
        tiles.add(
          Center(
            child: TextButton(
              onPressed: () => setState(() => _showAll = true),
              child: Text('See more', style: AppTextStyles.seeMore),
            ),
          ),
        );
      }
      return tiles;
    }

    if (state is StatusStatsFailure) {
      return [
        SizedBox(
          height: 300,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.read<StatusStatsBloc>().add(
                    const StatusStatsRequested(),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    return const [
      SizedBox(height: 300, child: Center(child: CircularProgressIndicator())),
    ];
  }

  void _toggleTile(int index) {
    setState(() {
      _expandedIndex = _expandedIndex == index ? null : index;
    });
  }

  Future<void> _refreshStatusStats(BuildContext context) async {
    final bloc = context.read<StatusStatsBloc>();
    final requestComplete = bloc.stream.firstWhere(
      (state) => state is StatusStatsLoaded || state is StatusStatsFailure,
    );
    bloc.add(const StatusStatsRequested());
    await requestComplete;
  }
}
