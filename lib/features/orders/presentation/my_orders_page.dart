import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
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

  static const List<({String key, String label})> _orderTypes = [
    (key: 'all', label: 'All Orders'),
    (key: 'draft', label: 'Draft'),
    (key: 'confirmed', label: 'Confirmed'),
    (key: 'cancelled', label: 'Cancelled'),
    (key: 'delivered', label: 'Delivered'),
    (key: 'partially_delivered', label: 'Partially Delivered'),
    (key: 'rescheduled', label: 'Rescheduled'),
    (key: 'failed_to_deliver', label: 'Failed to Deliver'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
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
        padding: const EdgeInsets.all(16),
        itemCount: _orderTypes.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.25,
        ),
        itemBuilder: (context, index) {
          final type = _orderTypes[index];
          return OrderTypeCard(
            label: type.label,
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
