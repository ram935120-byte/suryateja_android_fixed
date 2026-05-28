import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../models/order_model.dart';
import '../../models/mediator_model.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../../services/mediator_service.dart';
import '../../services/bill_service.dart';
import '../../widgets/app_card.dart';
import 'staff_notifications_screen.dart';
import 'mediator_approvals_screen.dart';
import 'staff_orders_screen.dart';
import 'loading_sheet_screen.dart';
import 'daily_sales_screen.dart';
import 'rates_update_screen.dart';
import 'bill_upload_screen.dart';
import '../../services/notification_service.dart';

class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});
  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  List<OrderModel> orders = [];
  List<MediatorModel> mediators = [];
  int bills = 0;
  bool loading = true;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      orders = await OrderService().getOrders();
      mediators = await MediatorService().getMediators();
      bills = (await BillService().getBills()).length;
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  void open(Widget screen) => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)).then((_) => load());

  @override
  Widget build(BuildContext context) {
    final stats = {
      'Pending Mediators': mediators.where((m) => m.status.toLowerCase().contains('pending')).length,
      'Approved Mediators': mediators.where((m) => m.status == 'Approved').length,
      'Orders Submitted': orders.length,
      'Pending Orders': orders.where((o) => o.status == 'Submitted').length,
      'Accepted Orders': orders.where((o) => o.status == 'Accepted').length,
      'Updated Orders': orders.where((o) => o.status == 'Updated by Mediator').length,
      'Bills Uploaded': bills,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Staff Dashboard')),
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            if (loading) const LinearProgressIndicator(),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: stats.entries
                  .map((e) => SizedBox(
                        width: (MediaQuery.of(context).size.width - 42) / 2,
                        child: AppCard(child: Column(children: [Text('${e.value}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), Text(e.key, textAlign: TextAlign.center)])),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ElevatedButton.icon(
                onPressed: () async {
                  try {
                    await NotificationService().enableForStaff();

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notifications enabled successfully'),
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$e')),
                    );
                  }
                },
                icon: const Icon(Icons.notifications_active),
                label: const Text('Enable Notifications'),
              ),
            ),
            ...[
              ['Notifications', Icons.notifications, () => open(const StaffNotificationsScreen())],
              ['Mediator Approvals', Icons.verified_user, () => open(const MediatorApprovalsScreen())],
              ['Orders', Icons.receipt_long, () => open(const StaffOrdersScreen())],
              ['Loading Sheet', Icons.local_shipping, () => open(const LoadingSheetScreen())],
              ['Daily Sales', Icons.today, () => open(const DailySalesScreen())],
              ['Update Rates', Icons.currency_rupee, () => open(const RatesUpdateScreen())],
              ['Bill Upload', Icons.upload_file, () => open(const BillUploadScreen())],
            ].map((x) => Padding(padding: const EdgeInsets.only(bottom: 8), child: ElevatedButton.icon(onPressed: x[2] as VoidCallback, icon: Icon(x[1] as IconData), label: Text(x[0] as String)))),
            ElevatedButton.icon(
              onPressed: () async {
                await context.read<AuthService>().logout();
                if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, AppRoutes.role, (_) => false);
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
