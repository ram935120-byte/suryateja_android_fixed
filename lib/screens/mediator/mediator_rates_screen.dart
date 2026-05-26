import 'package:flutter/material.dart';
import '../../services/rate_service.dart';
import '../../models/rate_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';

class MediatorRatesScreen extends StatefulWidget {
  const MediatorRatesScreen({super.key});
  @override
  State<MediatorRatesScreen> createState() => _MediatorRatesScreenState();
}

class _MediatorRatesScreenState extends State<MediatorRatesScreen> {
  List<RateModel> rates = [];
  bool loading = true;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      rates = await RateService().getRates();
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

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Current Rates')),
        body: loading
            ? const LoadingWidget()
            : RefreshIndicator(
                onRefresh: load,
                child: rates.isEmpty
                    ? const EmptyStateWidget('No current rates found.')
                    : ListView(
                        padding: const EdgeInsets.all(12),
                        children: rates
                            .map((r) => AppCard(
                                  child: ListTile(
                                    title: Text(r.productName),
                                    subtitle: Text(r.productKey),
                                    trailing: Text('₹${r.quintalRate}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                  ),
                                ))
                            .toList(),
                      ),
              ),
      );
}
