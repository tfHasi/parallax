import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../dashboard/presentation/dashboard_page.dart';
import '../bloc/orders_summary_bloc.dart';
import '../bloc/orders_summary_event.dart';
import '../bloc/orders_summary_state.dart';
import '../data/orders_repository.dart';
import 'order_list_page.dart';
import 'widgets/order_type_card.dart';

/// Provides summary state and displays the eight order-type counts.
class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersSummaryBloc(
        OrdersRepository(Dio(BaseOptions(baseUrl: baseUrl))),
      )..add(const OrdersSummaryRequested()),
      child: const _MyOrdersContent(),
    );
  }
}

/// Renders the order summary grid with loading, error, and refresh states.
class _MyOrdersContent extends StatelessWidget {
  const _MyOrdersContent();

  static const List<({String key, String label, String iconAsset})>
  _orderTypes = [
    (
      key: 'all',
      label: 'All Orders',
      iconAsset: 'lib/assets/icons/money_bag.png',
    ),
    (
      key: 'draft',
      label: 'Draft',
      iconAsset: 'lib/assets/icons/money_exchange.png',
    ),
    (
      key: 'confirmed',
      label: 'Confirmed',
      iconAsset: 'lib/assets/icons/tax.png',
    ),
    (
      key: 'cancelled',
      label: 'Cancelled',
      iconAsset: 'lib/assets/icons/analytics.png',
    ),
    (
      key: 'delivered',
      label: 'Delivered',
      iconAsset: 'lib/assets/icons/coins.png',
    ),
    (
      key: 'partially_delivered',
      label: 'Partially Delivered',
      iconAsset: 'lib/assets/icons/approval.png',
    ),
    (
      key: 'rescheduled',
      label: 'Rescheduled',
      iconAsset: 'lib/assets/icons/coins.png',
    ),
    (
      key: 'failed_to_deliver',
      label: 'Failed to Deliver',
      iconAsset: 'lib/assets/icons/approval.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const AppTopBar(title: 'My Orders'),
      drawer: AppDrawer(
        destinationLabel: 'Dashboard',
        destinationIcon: Icons.dashboard_outlined,
        onDestinationSelected: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const DashboardPage())),
      ),
      body: BlocBuilder<OrdersSummaryBloc, OrdersSummaryState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => _refreshSummary(context),
            child: _buildContent(context, state),
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, OrdersSummaryState state) {
    if (state is OrdersSummaryLoaded) {
      return GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        itemCount: _orderTypes.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 30,
          mainAxisSpacing: 20,
          childAspectRatio: 1,
        ),
        itemBuilder: (context, index) {
          final type = _orderTypes[index];
          return OrderTypeCard(
            label: type.label,
            iconAsset: type.iconAsset,
            count: state.counts[type.key] ?? 0,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    OrderListPage(statusKey: type.key, title: type.label),
              ),
            ),
          );
        },
      );
    }

    if (state is OrdersSummaryFailure) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 360,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.read<OrdersSummaryBloc>().add(
                      const OrdersSummaryRequested(),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(
          height: 360,
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
    );
  }

  Future<void> _refreshSummary(BuildContext context) async {
    final bloc = context.read<OrdersSummaryBloc>();
    final requestComplete = bloc.stream.firstWhere(
      (state) => state is OrdersSummaryLoaded || state is OrdersSummaryFailure,
    );
    bloc.add(const OrdersSummaryRequested());
    await requestComplete;
  }
}
