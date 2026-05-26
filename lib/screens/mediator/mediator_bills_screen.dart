import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/bill_model.dart';
import '../../services/bill_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';

class MediatorBillsScreen extends StatefulWidget {
  const MediatorBillsScreen({super.key});
  @override
  State<MediatorBillsScreen> createState() => _MediatorBillsScreenState();
}

class _MediatorBillsScreenState extends State<MediatorBillsScreen> {
  List<BillModel> items = [];
  bool loading = true;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      items = await BillService().getMediatorBills();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> whatsapp(BillModel bill) async {
    final message = 'Surya Teja Rice Industries\n\nBill Copy\nBill No: ${bill.billNo}\nBill Date: ${bill.billDate}\nDownload: ${bill.fileUrl}\n\nThank you.';
    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(message)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Bill Copies')),
        body: loading
            ? const LoadingWidget()
            : RefreshIndicator(
                onRefresh: load,
                child: items.isEmpty
                    ? const EmptyStateWidget('No bill copies found.')
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final b = items[i];
                          return AppCard(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('Bill No: ${b.billNo.isEmpty ? '-' : b.billNo}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('Bill Date: ${b.billDate}'),
                              Text('File: ${b.fileName}'),
                              if (b.notes.isNotEmpty) Text('Notes: ${b.notes}'),
                              Wrap(spacing: 8, children: [
                                ElevatedButton.icon(onPressed: () => openUrl(b.fileUrl), icon: const Icon(Icons.open_in_new), label: const Text('Open')),
                                ElevatedButton.icon(onPressed: () => whatsapp(b), icon: const Icon(Icons.share), label: const Text('WhatsApp')),
                              ]),
                            ]),
                          );
                        },
                      ),
              ),
      );
}
