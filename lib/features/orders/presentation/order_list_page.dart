import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
import '../bloc/export_cubit.dart';
import '../bloc/orders_list_bloc.dart';
import '../bloc/orders_list_event.dart';
import '../bloc/orders_list_state.dart';
import '../bloc/remarks_bloc.dart';
import '../data/export_service.dart';
import '../data/order_model.dart';
import '../data/orders_repository.dart';
import 'order_details_sheet.dart';
import 'widgets/status_chip.dart';

/// Loads and displays orders filtered by the selected order type.
class OrderListPage extends StatelessWidget {
  const OrderListPage({
    required this.statusKey,
    required this.title,
    super.key,
  });

  final String statusKey;
  final String title;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => OrdersListBloc(
            OrdersRepository(Dio(BaseOptions(baseUrl: baseUrl))),
          )..add(OrdersRequested(statusKey)),
        ),
        BlocProvider(create: (_) => ExportCubit(ExportService())),
      ],
      child: _OrderListContent(title: title, statusKey: statusKey),
    );
  }
}

/// Renders order rows and opens an order's details sheet.
class _OrderListContent extends StatelessWidget {
  const _OrderListContent({required this.title, required this.statusKey});

  final String title;
  final String statusKey;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ExportCubit, ExportState>(
      listener: (context, state) {
        if (state is ExportSuccess) {
          final message = state.result.uploadedToFirestore
              ? 'Excel saved and opened; uploaded to Firestore.'
              : 'Excel saved and opened locally; too large to upload to Firestore.';
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        } else if (state is ExportFailure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(title),
          actions: [
            BlocBuilder<OrdersListBloc, OrdersListState>(
              builder: (context, ordersState) {
                return BlocBuilder<ExportCubit, ExportState>(
                  builder: (context, exportState) {
                    if (ordersState is! OrdersListLoaded) {
                      return const IconButton(
                        tooltip: 'Download as Excel',
                        onPressed: null,
                        icon: Icon(Icons.download),
                      );
                    }
                    if (exportState is ExportLoading) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }
                    return IconButton(
                      tooltip: 'Download as Excel',
                      icon: const Icon(Icons.download),
                      onPressed: () => context.read<ExportCubit>().exportOrders(
                        ordersState.orders,
                        statusKey,
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<OrdersListBloc, OrdersListState>(
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: () => _refreshOrders(context),
              child: _buildContent(context, state),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, OrdersListState state) {
    if (state is OrdersListLoaded) {
      if (state.orders.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 360, child: Center(child: Text('No orders'))),
          ],
        );
      }

      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: state.orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _OrderRow(order: state.orders[index]),
      );
    }

    if (state is OrdersListFailure) {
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
                    onPressed: () => context.read<OrdersListBloc>().add(
                      OrdersRequested(statusKey),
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

  Future<void> _refreshOrders(BuildContext context) async {
    final bloc = context.read<OrdersListBloc>();
    final requestComplete = bloc.stream.firstWhere(
      (state) => state is OrdersListLoaded || state is OrdersListFailure,
    );
    bloc.add(OrdersRequested(statusKey));
    await requestComplete;
  }
}

/// Shows one order's identifier, status, and details action.
class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                order.id,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            StatusChip(status: order.status),
            IconButton(
              tooltip: 'Order details',
              icon: const Icon(Icons.more_vert),
              onPressed: () => _showOrderDetails(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showOrderDetails(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider(
        create: (_) =>
            RemarksBloc(OrdersRepository(Dio(BaseOptions(baseUrl: baseUrl)))),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (_, scrollController) => OrderDetailsSheet(
            order: order,
            scrollController: scrollController,
          ),
        ),
      ),
    );
  }
}
