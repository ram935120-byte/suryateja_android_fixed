import 'package:flutter/material.dart';
import '../../models/mediator_model.dart';
import '../../services/mediator_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_chip.dart';

class MediatorApprovalsScreen extends StatefulWidget {
  const MediatorApprovalsScreen({super.key});
  @override
  State<MediatorApprovalsScreen> createState() => _MediatorApprovalsScreenState();
}

class _MediatorApprovalsScreenState extends State<MediatorApprovalsScreen> {
  final service = MediatorService();
  List<MediatorModel> items = [];
  bool loading = true;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      items = await service.getMediators();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> act(Future<void> future, String success) async {
    try {
      await future;
      await load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> reset(String mobile) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset Password'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'New password'), obscureText: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (value != null && value.length >= 6) {
      await act(service.resetPassword(mobile, value), 'Password reset successfully.');
    } else if (value != null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password must be at least 6 characters.')));
    }
  }

  Future<void> verification(MediatorModel mediator) async {
    String status = mediator.verificationStatus.isEmpty ? 'Pending Call Verification' : mediator.verificationStatus;
    final notes = TextEditingController(text: mediator.verificationNotes);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Verification - ${mediator.companyName}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(
            value: status,
            items: ['Pending Call Verification', 'Call Completed', 'Verified', 'No Response', 'Callback Requested', 'Invalid Details']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => status = v ?? status,
            decoration: const InputDecoration(labelText: 'Verification Status'),
          ),
          TextField(controller: notes, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Verification Notes')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true) await act(service.updateVerification(mediator.mobile, status, notes.text.trim()), 'Verification updated.');
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mediator Approvals')),
        body: loading
            ? const LoadingWidget()
            : RefreshIndicator(
                onRefresh: load,
                child: items.isEmpty
                    ? const EmptyStateWidget('No mediators found.')
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final m = items[i];
                          return AppCard(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(m.companyName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              Text('Mobile: ${m.mobile}'),
                              Wrap(spacing: 8, children: [StatusChip(m.status), StatusChip(m.verificationStatus), StatusChip(m.canViewRates ? 'Rates Enabled' : 'Rates Disabled')]),
                              if (m.verificationNotes.isNotEmpty) Text('Notes: ${m.verificationNotes}'),
                              Wrap(spacing: 8, runSpacing: 4, children: [
                                ElevatedButton(onPressed: () => act(service.approve(m.mobile), 'Mediator approved.'), child: const Text('Approve')),
                                OutlinedButton(onPressed: () => act(service.reject(m.mobile), 'Mediator rejected.'), child: const Text('Reject')),
                                OutlinedButton(onPressed: () => act(service.rateAccess(m.mobile, !m.canViewRates), 'Rate access updated.'), child: Text(m.canViewRates ? 'Disable Rates' : 'Enable Rates')),
                                OutlinedButton(onPressed: () => verification(m), child: const Text('Verification')),
                                TextButton(onPressed: () => reset(m.mobile), child: const Text('Reset Password')),
                              ]),
                            ]),
                          );
                        },
                      ),
              ),
      );
}
