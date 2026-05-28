import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';

import 'mediator_rates_screen.dart';
import 'create_order_screen.dart';
import 'order_history_screen.dart';
import 'mediator_bills_screen.dart';

class MediatorDashboardScreen extends StatelessWidget {
  const MediatorDashboardScreen({super.key});

  void open(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mediator Dashboard'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const SizedBox(height: 10),

          ElevatedButton.icon(
            onPressed: () async {
              try {
                await NotificationService().enableForMediator(
                  mobile: auth.mobile ?? '',
                  companyName: auth.companyName ?? '',
                );

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Notifications enabled successfully',
                    ),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$e')),
                );
              }
            },
            icon: const Icon(Icons.notifications_active),
            label: const Text('Enable Notifications'),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () =>
                open(context, const MediatorRatesScreen()),
            icon: const Icon(Icons.currency_rupee),
            label: const Text('Current Rates'),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () =>
                open(context, const CreateOrderScreen()),
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Create Order'),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () =>
                open(context, const OrderHistoryScreen()),
            icon: const Icon(Icons.history),
            label: const Text('Order History'),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () =>
                open(context, const MediatorBillsScreen()),
            icon: const Icon(Icons.receipt_long),
            label: const Text('Bill Copies'),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () async {
              await context.read<AuthService>().logout();

              if (!context.mounted) return;

              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.role,
                    (_) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}