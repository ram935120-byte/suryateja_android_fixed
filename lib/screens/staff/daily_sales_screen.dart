import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_chip.dart';

class DailySalesScreen extends StatefulWidget {
  const DailySalesScreen({super.key});
  @override
  State<DailySalesScreen> createState() => _DailySalesScreenState();
}

class _DailySalesScreenState extends State<DailySalesScreen> {
  String date = DateFormat('yyyy-MM-dd').format(DateTime.now());
  List<OrderModel> items = [];
  bool loading = true;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      items = await OrderService().dailySales(date);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> pick() async {
    final picked = await showDatePicker(context: context, firstDate: DateTime(2024), lastDate: DateTime(2035), initialDate: DateTime.tryParse(date) ?? DateTime.now());
    if (picked != null) {
      date = DateFormat('yyyy-MM-dd').format(picked);
      load();
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Daily Sales')),
        body: loading
            ? const LoadingWidget()
            : RefreshIndicator(
                onRefresh: load,
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    ElevatedButton.icon(onPressed: pick, icon: const Icon(Icons.calendar_month), label: Text(date)),
                    if (items.isEmpty) const EmptyStateWidget('No daily sales orders found.'),
                    ...items.map((o) => AppCard(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(o.companyName, style: const TextStyle(fontWeight: FontWeight.bold)), StatusChip(o.status)]),
                            Text('Party: ${o.partyName}'),
                            Text('Quantity: ${o.quantity}'),
                            Text('Price: ₹${o.orderPrice}'),
                            Text('Variety: ${o.variety}'),
                            Text('Loading: ${o.loadingType}${o.loadingDate.isNotEmpty ? ' • ${o.loadingDate}' : ''}'),
                          ]),
                        )),
                  ],
                ),
              ),
      );
}
