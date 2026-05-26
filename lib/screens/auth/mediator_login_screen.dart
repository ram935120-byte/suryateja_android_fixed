import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class MediatorLoginScreen extends StatefulWidget {
  const MediatorLoginScreen({super.key});
  @override
  State<MediatorLoginScreen> createState() => _MediatorLoginScreenState();
}

class _MediatorLoginScreenState extends State<MediatorLoginScreen> {
  final mobile = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  Future<void> submit() async {
    final m = mobile.text.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(m)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid registered mobile number.')));
      return;
    }
    if (password.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter password.')));
      return;
    }
    setState(() => loading = true);
    try {
      await context.read<AuthService>().mediatorLogin(m, password.text.trim());
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, AppRoutes.mediatorDashboard, (_) => false);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mediator Login')),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            AppTextField(controller: mobile, label: 'Mobile Number', keyboardType: TextInputType.phone),
            AppTextField(controller: password, label: 'Password', obscure: true),
            AppButton(text: loading ? 'Please wait...' : 'Login', onPressed: loading ? null : submit),
            TextButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.mediatorRegister), child: const Text('No login? Register')),
          ],
        ),
      );
}
