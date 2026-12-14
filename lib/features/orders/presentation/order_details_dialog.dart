import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/timeline_item.dart';
import '../bloc/remarks_bloc.dart';
import '../bloc/remarks_event.dart';
import '../bloc/remarks_state.dart';
import '../data/order_model.dart';
import 'widgets/history_tab.dart';
import 'widgets/invoice_tab.dart';
import 'widgets/order_summary_header.dart';
import 'widgets/remarks_tab.dart';

/// Shows order details and history in a centered dialog.
class OrderDetailsDialog extends StatefulWidget {
  const OrderDetailsDialog({required this.order, super.key});

  final Order order;

  @override
  State<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

/// Controls the details-to-tabs transition and submitted remarks.
class _OrderDetailsDialogState extends State<OrderDetailsDialog> {
  static const _tabLabels = [
    'Order History',
    'Invoice History',
    'General Remark',
  ];

  late final TextEditingController _remarkController;
  late final List<Remark> _remarks;
  bool _showTabs = false;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _remarkController = TextEditingController();
    _remarks = List.of(widget.order.remarks);
  }

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return BlocListener<RemarksBloc, RemarksState>(
      listener: (context, state) {
        if (state is RemarkAdded) {
          setState(() {
            _remarks.add(state.remark);
            _remarkController.clear();
          });
        } else if (state is RemarkFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Dialog(
        alignment: Alignment.topCenter,
        insetPadding: const EdgeInsets.fromLTRB(12, 100, 12, 12),
        backgroundColor: AppColors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        child: SizedBox(
          height: screenHeight * 0.8,
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  constraints: const BoxConstraints.tightFor(
                    width: 36,
                    height: 36,
                  ),
                  padding: EdgeInsets.zero,
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close,
                    size: 14,
                    color: AppColors.closeIcon,
                  ),
                ),
              ),
              Expanded(child: _showTabs ? _buildTabs() : _buildDetails()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetails() {
    return Column(
      children: [
        Text('View Order Details', style: AppTextStyles.detailDialogTitle),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 8),
            child: Column(
              children: [
                TimelineItem(
                  isLast: false,
                  child: OrderSummaryHeader(order: widget.order),
                ),
                TimelineItem(
                  isLast: false,
                  child: _MerchantDetails(merchant: widget.order.merchant),
                ),
                TimelineItem(
                  isLast: false,
                  child: _CustomerDetails(customer: widget.order.customer),
                ),
                TimelineItem(
                  isLast: true,
                  child: _DestinationDetails(customer: widget.order.customer),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Show order history',
          onPressed: () => setState(() => _showTabs = true),
          icon: const Icon(
            Icons.keyboard_double_arrow_down,
            size: 24,
            color: AppColors.menuIcon,
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              for (var index = 0; index < _tabLabels.length; index++)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedTab = index),
                    child: Column(
                      children: [
                        Text(
                          _tabLabels[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.detailsTab,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 74,
                          height: 3,
                          color: _selectedTab == index
                              ? AppColors.timelineDot
                              : Colors.transparent,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: switch (_selectedTab) {
            0 => HistoryTab(items: widget.order.history),
            1 => InvoiceTab(items: widget.order.invoices),
            _ => RemarksTab(
              remarks: _remarks,
              controller: _remarkController,
              isAdding: context.watch<RemarksBloc>().state is RemarkAdding,
              onChanged: (_) => setState(() {}),
              onAdd: () => context.read<RemarksBloc>().add(
                AddRemarkRequested(
                  widget.order.id,
                  _remarkController.text.trim(),
                ),
              ),
            ),
          },
        ),
      ],
    );
  }
}

/// Displays the merchant fields in the details timeline.
class _MerchantDetails extends StatelessWidget {
  const _MerchantDetails({required this.merchant});

  final Merchant merchant;

  @override
  Widget build(BuildContext context) {
    return _DetailSection(
      title: 'Merchant Details',
      lines: [
        merchant.name,
        merchant.code,
        'Pickup Address: ${merchant.pickupAddress}',
        'Origin City: ${merchant.originCity}',
        'Origin Warehouse: ${merchant.originWarehouse}',
      ],
    );
  }
}

/// Displays the customer fields and destination marker.
class _CustomerDetails extends StatelessWidget {
  const _CustomerDetails({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Customer Details', style: AppTextStyles.detailHeading),
        const SizedBox(height: 4),
        _DetailLine(customer.name),
        _DetailLine(customer.city),
        _DetailLine(customer.email),
        _DetailLine(customer.phone),
      ],
    );
  }
}

/// Marks the customer's destination fields as a separate timeline event.
class _DestinationDetails extends StatelessWidget {
  const _DestinationDetails({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DetailLine('Destination City: ${customer.destinationCity}'),
        _DetailLine('Destination Warehouse: ${customer.destinationWarehouse}'),
      ],
    );
  }
}

/// Renders a titled section with a list of plain-text fields.
class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.detailHeading),
        const SizedBox(height: 4),
        for (final line in lines) _DetailLine(line),
      ],
    );
  }
}

/// Renders one line in the order detail sections.
class _DetailLine extends StatelessWidget {
  const _DetailLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text(text, style: AppTextStyles.detailText),
    );
  }
}
