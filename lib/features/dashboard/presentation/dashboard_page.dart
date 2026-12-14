import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../orders/presentation/my_orders_page.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../data/dashboard_repository.dart';
import 'widgets/finance_stats_card.dart';
import 'widgets/order_stats_card.dart';
import 'widgets/status_card.dart';

/// Provides dashboard state and starts loading when the page is opened.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DashboardBloc(DashboardRepository(Dio(BaseOptions(baseUrl: baseUrl))))
            ..add(const DashboardRequested()),
      child: const _DashboardContent(),
    );
  }
}

/// Renders dashboard states and refreshes data on user request.
class _DashboardContent extends StatelessWidget {
  const _DashboardContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const AppTopBar(title: 'Dashboard'),
      drawer: AppDrawer(
        destinationLabel: 'My Orders',
        destinationIcon: Icons.receipt_long,
        onDestinationSelected: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const MyOrdersPage())),
      ),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => _refreshDashboard(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
              children: _buildContent(context, state),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context, DashboardState state) {
    if (state is DashboardLoaded) {
      return [
        OrderStatsCard(
          orderCount: state.data.orders.count,
          totalDeliveryCharge: state.data.orders.totalDeliveryCharge,
        ),
        const SizedBox(height: 20),
        FinanceStatsCard(
          invoiceValue: state.data.finance.invoiceValue,
          pendingInvoice: state.data.finance.pendingInvoice,
          paidInvoiceValue: state.data.finance.paidInvoiceValue,
          approvedInvoice: state.data.finance.approvedInvoice,
        ),
        const SizedBox(height: 20),
        StatusCard(statuses: state.data.statuses),
        const SizedBox(height: 20),
        Center(
          child: Text('Powered by curfox.lk', style: AppTextStyles.footer),
        ),
      ];
    }

    if (state is DashboardFailure) {
      return [
        SizedBox(
          height: 320,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.read<DashboardBloc>().add(
                    const DashboardRequested(),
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
      SizedBox(height: 320, child: Center(child: CircularProgressIndicator())),
    ];
  }

  Future<void> _refreshDashboard(BuildContext context) async {
    final bloc = context.read<DashboardBloc>();
    final requestComplete = bloc.stream.firstWhere(
      (state) => state is DashboardLoaded || state is DashboardFailure,
    );
    bloc.add(const DashboardRequested());
    await requestComplete;
  }
}
