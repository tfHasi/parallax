import 'package:material_ui/material_ui.dart';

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

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return DefaultTabController(
      length: 3,
      child: ListView(
        controller: widget.scrollController,
        padding: const EdgeInsets.all(16),
        children: [
          Text('Order Details', style: Theme.of(context).textTheme.titleLarge),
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
                  _remarksTab(order.remarks),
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

  Widget _remarksTab(List<Remark> remarks) {
    if (remarks.isEmpty) return const Center(child: Text('Nothing here yet'));

    return ListView.builder(
      itemCount: remarks.length,
      itemBuilder: (context, index) {
        final remark = remarks[index];
        return ListTile(title: Text(remark.text), subtitle: Text(remark.date));
      },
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
