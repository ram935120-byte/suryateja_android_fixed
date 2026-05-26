import 'package:flutter/material.dart';
import '../core/app_routes.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              const SizedBox(height: 54),
              const Icon(Icons.storefront, size: 86),
              const SizedBox(height: 20),
              const Text('Suryateja Order Management', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Staff and mediator operations app', textAlign: TextAlign.center),
              const SizedBox(height: 28),
              AppCard(
                child: Column(
                  children: [
                    AppButton(text: 'Staff Login', icon: Icons.admin_panel_settings, onPressed: () => Navigator.pushNamed(context, AppRoutes.staffLogin)),
                    AppButton(text: 'Mediator Login', icon: Icons.person, onPressed: () => Navigator.pushNamed(context, AppRoutes.mediatorLogin)),
                    AppButton(text: 'Mediator Register', icon: Icons.app_registration, onPressed: () => Navigator.pushNamed(context, AppRoutes.mediatorRegister)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
