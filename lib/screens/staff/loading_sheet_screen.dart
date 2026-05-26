import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_chip.dart';

class LoadingSheetScreen extends StatefulWidget {
  const LoadingSheetScreen({super.key});
  @override
  State<LoadingSheetScreen> createState() => _LoadingSheetScreenState();
}

class _LoadingSheetScreenState extends State<LoadingSheetScreen> {
  final service = OrderService();
  String date = DateFormat('yyyy-MM-dd').format(DateTime.now());
  List<OrderModel> sheet = [];
  List<OrderModel> all = [];
  bool loading = true;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      sheet = await service.loadingSheet(date);
      all = await service.getOrders();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> pickDate() async {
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
        appBar: AppBar(title: const Text('Loading Sheet')),
        body: loading
            ? const LoadingWidget()
            : RefreshIndicator(
                onRefresh: load,
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    ElevatedButton.icon(onPressed: pickDate, icon: const Icon(Icons.calendar_month), label: Text(date)),
                    const SizedBox(height: 8),
                    const Text('Date-wise Loading Sheet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    if (sheet.isEmpty) const EmptyStateWidget('No loading sheet orders found.'),
                    ...sheet.map((o) => AppCard(
                          child: ListTile(
                            title: Text('${o.partyName} • ${o.quantity}'),
                            subtitle: Text('${o.companyName}\n${o.variety} • ₹${o.orderPrice}'),
                            trailing: IconButton(icon: const Icon(Icons.remove_circle), onPressed: () async { await service.removeLoading(o.id); await load(); }),
                            isThreeLine: true,
                            leading: StatusChip(o.status),
                          ),
                        )),
                    const Divider(),
                    const Text('Add Orders to Loading Sheet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    ...all.where((o) => !o.todayLoading && o.status != 'Completed' && o.status != 'Rejected').map((o) => AppCard(
                          child: ListTile(
                            title: Text('${o.partyName} • ${o.quantity}'),
                            subtitle: Text('${o.companyName}\n${o.variety} • ${o.status}'),
                            trailing: IconButton(icon: const Icon(Icons.add_circle), onPressed: () async { await service.addLoading(o.id, date); await load(); }),
                            isThreeLine: true,
                          ),
                        )),
                  ],
                ),
              ),
      );
}
