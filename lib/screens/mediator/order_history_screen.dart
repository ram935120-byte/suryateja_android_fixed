import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_chip.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});
  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final service = OrderService();
  List<OrderModel> items = [];
  bool loading = true;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      items = await service.getOrders();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> edit(OrderModel order) async {
    final controller = TextEditingController(text: [
      if (order.partyName.isNotEmpty) 'Party Name: ${order.partyName}',
      if (order.quantity.isNotEmpty) 'Quantity: ${order.quantity}',
      'Price: ₹${order.orderPrice} / Quintal',
      if (order.variety.isNotEmpty) 'Variety: ${order.variety}',
      if (order.loadingType.isNotEmpty) 'Loading: ${order.loadingType}',
    ].join('\n'));
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Update Order ${order.id}'),
        content: TextField(controller: controller, minLines: 6, maxLines: 10, decoration: const InputDecoration(labelText: 'Order update')),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Submit Update'))],
      ),
    );
    if (ok == true) {
      try {
        await service.mediatorUpdate(order.id, controller.text.trim());
        await load();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order updated.')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Order History')),
        body: loading
            ? const LoadingWidget()
            : RefreshIndicator(
                onRefresh: load,
                child: items.isEmpty
                    ? const EmptyStateWidget('No orders found.')
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final o = items[i];
                          return AppCard(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Order ID: ${o.id}', style: const TextStyle(fontWeight: FontWeight.bold)), StatusChip(o.status)]),
                              Text('Party: ${o.partyName}'),
                              Text('Qty: ${o.quantity} • Price: ₹${o.orderPrice}'),
                              Text('Variety: ${o.variety}'),
                              Text('Loading: ${o.loadingType}${o.loadingDate.isNotEmpty ? ' • ${o.loadingDate}' : ''}'),
                              if (o.staffComment.isNotEmpty) Text('Staff Comment: ${o.staffComment}'),
                              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => edit(o), child: const Text('Edit / Update'))),
                            ]),
                          );
                        },
                      ),
              ),
      );
}
