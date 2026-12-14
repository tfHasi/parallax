import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../dashboard/presentation/dashboard_page.dart';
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
        backgroundColor: AppColors.pageBackground,
        appBar: const AppTopBar(title: 'My Orders'),
        drawer: AppDrawer(
          destinationLabel: 'Dashboard',
          destinationIcon: Icons.dashboard_outlined,
          onDestinationSelected: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const DashboardPage()),
          ),
        ),
        body: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: BlocBuilder<OrdersListBloc, OrdersListState>(
                builder: (context, state) {
                  return RefreshIndicator(
                    onRefresh: () => _refreshOrders(context),
                    child: _buildContent(context, state),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: Row(
        children: [
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            tooltip: 'Back',
            icon: const Icon(
              Icons.chevron_left,
              size: 24,
              color: AppColors.menuIcon,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.appBarTitle,
            ),
          ),
          _buildHeaderDownload(context),
        ],
      ),
    );
  }

  Widget _buildHeaderDownload(BuildContext context) {
    return BlocBuilder<OrdersListBloc, OrdersListState>(
      builder: (context, ordersState) {
        return BlocBuilder<ExportCubit, ExportState>(
          builder: (context, exportState) {
            if (exportState is ExportLoading) {
              return const SizedBox(
                width: 40,
                height: 40,
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }

            final isLoaded = ordersState is OrdersListLoaded;
            return IconButton(
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
              tooltip: 'Download as Excel',
              onPressed: isLoaded
                  ? () => context.read<ExportCubit>().exportOrders(
                      ordersState.orders,
                      statusKey,
                    )
                  : null,
              icon: Opacity(
                opacity: isLoaded ? 1 : 0.45,
                child: Image.asset(
                  'lib/assets/icons/download.png',
                  width: 25,
                  height: 25,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, OrdersListState state) {
    if (state is OrdersListLoaded) {
      if (state.orders.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 17),
          children: const [
            SizedBox(height: 360, child: Center(child: Text('No orders'))),
          ],
        );
      }

      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
        itemCount: state.orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 7),
        itemBuilder: (context, index) => _OrderRow(order: state.orders[index]),
      );
    }

    if (state is OrdersListFailure) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 17),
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
      padding: const EdgeInsets.symmetric(horizontal: 17),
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
    return AppCard(
      radius: 8,
      child: SizedBox(
        height: 57,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      order.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.orderId,
                    ),
                  ),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 0.5,
                    ),
                    child: StatusChip(status: order.status),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 28,
                      height: 28,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: 'Order details',
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppColors.orderIdGrey,
                    ),
                    onPressed: () => _showOrderDetails(context),
                  ),
                ],
              );
            },
          ),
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
