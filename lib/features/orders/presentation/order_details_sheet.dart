import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/remarks_bloc.dart';
import '../bloc/remarks_event.dart';
import '../bloc/remarks_state.dart';
import '../data/order_model.dart';

/// Shows order, merchant, customer, and history details in a draggable sheet.
class OrderDetailsSheet extends StatefulWidget {
  const OrderDetailsSheet({
    required this.order,
    required this.scrollController,
    super.key,
  });

  final Order order;
  final ScrollController scrollController;

  @override
  State<OrderDetailsSheet> createState() => _OrderDetailsSheetState();
}

/// Controls when the order history tabs are revealed.
class _OrderDetailsSheetState extends State<OrderDetailsSheet> {
  bool _showHistory = false;
  late final TextEditingController _remarkController;
  late final List<Remark> _remarks;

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
    final order = widget.order;

    return BlocListener<RemarksBloc, RemarksState>(
      listener: (context, state) {
        if (state is RemarkAdded) {
          setState(() => _remarks.add(state.remark));
          _remarkController.clear();
        } else if (state is RemarkFailure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: DefaultTabController(
        length: 3,
        child: ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Order Details',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text('Order ID: ${order.id}'),
            Text('COD: Rs ${_formatAmount(order.cod)}'),
            Text('Weight: ${order.weight}'),
            Text('Created on: ${order.createdOn}'),
            const SizedBox(height: 20),
            _PartySection(title: 'Merchant Details', party: order.merchant),
            const SizedBox(height: 12),
            _PartySection(title: 'Customer Details', party: order.customer),
            if (_showHistory) ...[
              const SizedBox(height: 16),
              const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Order History'),
                  Tab(text: 'Invoice History'),
                  Tab(text: 'General Remark'),
                ],
              ),
              SizedBox(
                height: 280,
                child: TabBarView(
                  children: [
                    _orderHistoryTab(order.history),
                    _invoiceHistoryTab(order.invoices),
                    _remarksTab(),
                  ],
                ),
              ),
            ],
            if (!_showHistory)
              Center(
                child: IconButton(
                  tooltip: 'Show order history',
                  icon: const Icon(Icons.keyboard_double_arrow_down),
                  onPressed: () => setState(() => _showHistory = true),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _orderHistoryTab(List<HistoryItem> items) {
    if (items.isEmpty) return const Center(child: Text('Nothing here yet'));

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ListTile(title: Text(item.title), subtitle: Text(item.date));
      },
    );
  }

  Widget _invoiceHistoryTab(List<InvoiceItem> items) {
    if (items.isEmpty) return const Center(child: Text('Nothing here yet'));

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ListTile(
          title: Text(item.title),
          subtitle: Text(item.date),
          trailing: Text('Rs ${_formatAmount(item.amount)}'),
        );
      },
    );
  }

  Widget _remarksTab() {
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        if (_remarks.isEmpty)
          const ListTile(title: Text('Nothing here yet'))
        else
          ..._remarks.map(
            (remark) =>
                ListTile(title: Text(remark.text), subtitle: Text(remark.date)),
          ),
        TextField(
          controller: _remarkController,
          decoration: const InputDecoration(
            labelText: 'Add a remark',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        BlocBuilder<RemarksBloc, RemarksState>(
          builder: (context, state) {
            final isAdding = state is RemarkAdding;
            return Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: isAdding || _remarkController.text.trim().isEmpty
                    ? null
                    : () => context.read<RemarksBloc>().add(
                        AddRemarkRequested(
                          widget.order.id,
                          _remarkController.text.trim(),
                        ),
                      ),
                child: const Text('Add'),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Displays the contact fields for a merchant or customer.
class _PartySection extends StatelessWidget {
  const _PartySection({required this.title, required this.party});

  final String title;
  final Party party;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(party.name),
          subtitle: Text('${party.phone}\n${party.address}'),
        ),
      ],
    );
  }
}

String _formatAmount(num amount) {
  final text = amount == amount.roundToDouble()
      ? amount.toInt().toString()
      : amount.toString();
  final parts = text.split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return parts.length > 1 ? '$whole.${parts.last}' : whole;
}
