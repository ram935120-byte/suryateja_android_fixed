import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final auth = context.read<AuthService>();
      await auth.load();
      if (!mounted) return;
      if (auth.role == 'staff') {
        Navigator.pushReplacementNamed(context, AppRoutes.staffDashboard);
      } else if (auth.role == 'mediator') {
        Navigator.pushReplacementNamed(context, AppRoutes.mediatorDashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.role);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.rice_bowl, size: 84, color: AppTheme.gold),
              SizedBox(height: 16),
              Text('SURYA TEJA', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: AppTheme.green)),
              Text('Order Management', style: TextStyle(color: AppTheme.green)),
              SizedBox(height: 22),
              CircularProgressIndicator(),
            ],
          ),
        ),
      );
}
