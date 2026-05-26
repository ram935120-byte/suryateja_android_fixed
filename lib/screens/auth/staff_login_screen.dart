import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});
  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter email and password.')));
      return;
    }
    setState(() => loading = true);
    try {
      await context.read<AuthService>().staffLogin(email.text.trim(), password.text.trim());
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, AppRoutes.staffDashboard, (_) => false);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Staff Login')),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            AppTextField(controller: email, label: 'Email', keyboardType: TextInputType.emailAddress),
            AppTextField(controller: password, label: 'Password', obscure: true),
            AppButton(text: loading ? 'Please wait...' : 'Login', onPressed: loading ? null : submit),
          ],
        ),
      );
}
