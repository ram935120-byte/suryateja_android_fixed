import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_chip.dart';

class StaffOrdersScreen extends StatefulWidget {
  const StaffOrdersScreen({super.key});
  @override
  State<StaffOrdersScreen> createState() => _StaffOrdersScreenState();
}

class _StaffOrdersScreenState extends State<StaffOrdersScreen> {
  final service = OrderService();
  List<OrderModel> all = [];
  String statusFilter = '';
  String search = '';
  bool loading = true;

  List<OrderModel> get items => all.where((o) {
        final statusOk = statusFilter.isEmpty || o.status == statusFilter;
        final term = search.toLowerCase();
        final searchOk = term.isEmpty || '${o.companyName} ${o.mobile} ${o.partyName} ${o.variety}'.toLowerCase().contains(term);
        return statusOk && searchOk;
      }).toList();

  Future<void> load() async {
    setState(() => loading = true);
    try {
      all = await service.getOrders();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> update(OrderModel order) async {
    String status = order.status == 'Rejected' || order.status == 'Completed' ? order.status : 'Accepted';
    final comment = TextEditingController(text: order.staffComment);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Update Order ${order.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: status,
              items: ['Accepted', 'Rejected', 'Completed'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => status = v ?? status,
              decoration: const InputDecoration(labelText: 'Status'),
            ),
            TextField(controller: comment, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Staff Comment')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true) {
      try {
        await service.updateStatus(order.id, status, comment.text.trim().isEmpty ? 'Updated by staff' : comment.text.trim());
        await load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> addToLoading(OrderModel order) async {
    try {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      await service.addLoading(order.id, today);
      await load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to loading sheet.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Orders')),
        body: loading
            ? const LoadingWidget()
            : RefreshIndicator(
                onRefresh: load,
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    TextField(
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Search company, party, mobile, variety'),
                      onChanged: (v) => setState(() => search = v),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: statusFilter,
                      items: ['', 'Submitted', 'Updated by Mediator', 'Accepted', 'Rejected', 'Completed']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e.isEmpty ? 'All Status' : e)))
                          .toList(),
                      onChanged: (v) => setState(() => statusFilter = v ?? ''),
                    ),
                    const SizedBox(height: 10),
                    if (items.isEmpty) const EmptyStateWidget('No orders found.'),
                    ...items.map((o) => AppCard(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Order ID: ${o.id}', style: const TextStyle(fontWeight: FontWeight.bold)), StatusChip(o.status)]),
                            Text('Company: ${o.companyName}'),
                            Text('Mobile: ${o.mobile}'),
                            Text('Party: ${o.partyName}'),
                            Text('Qty: ${o.quantity} • Price: ₹${o.orderPrice}/Qtl'),
                            Text('Variety: ${o.variety}'),
                            Text('Loading: ${o.loadingType}${o.loadingDate.isNotEmpty ? ' • ${o.loadingDate}' : ''}'),
                            if (o.staffComment.isNotEmpty) Text('Staff Comment: ${o.staffComment}'),
                            Wrap(spacing: 8, children: [
                              ElevatedButton(onPressed: () => update(o), child: const Text('Update Status')),
                              OutlinedButton(onPressed: o.todayLoading ? null : () => addToLoading(o), child: Text(o.todayLoading ? 'Already in Loading' : 'Add to Loading')),
                            ]),
                          ]),
                        )),
                  ],
                ),
              ),
      );
}
