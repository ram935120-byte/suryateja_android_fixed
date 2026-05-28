import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'core/app_theme.dart';
import 'core/app_routes.dart';
import 'services/auth_service.dart';

import 'screens/splash_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/auth/staff_login_screen.dart';
import 'screens/auth/mediator_login_screen.dart';
import 'screens/auth/mediator_register_screen.dart';
import 'screens/staff/staff_dashboard_screen.dart';
import 'screens/mediator/mediator_dashboard_screen.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(
    _firebaseMessagingBackgroundHandler,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthService()..load(),
      child: const SuryatejaApp(),
    ),
  );
}

class SuryatejaApp extends StatelessWidget {
  const SuryatejaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Suryateja',
      theme: AppTheme.theme(),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.role: (_) => const RoleSelectionScreen(),
        AppRoutes.staffLogin: (_) => const StaffLoginScreen(),
        AppRoutes.mediatorLogin: (_) => const MediatorLoginScreen(),
        AppRoutes.mediatorRegister: (_) => const MediatorRegisterScreen(),
        AppRoutes.staffDashboard: (_) => const StaffDashboardScreen(),
        AppRoutes.mediatorDashboard: (_) => const MediatorDashboardScreen(),
      },
    );
  }
}
