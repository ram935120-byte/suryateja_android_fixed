import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../../widgets/app_text_field.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});
  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final party = TextEditingController();
  final qty = TextEditingController();
  final price = TextEditingController();
  final service = OrderService();
  final varieties = const [
    'Surya Teja HMT Premium Rice',
    'Old Surya Teja Joker JSR Steam Rice',
    'Surya Teja Joker JSR Steam Rice',
    'Surya Teja KNM Steam Rice',
    'Surya Teja RNR Boiled Rice',
    'Surya Teja JSR Boiled Rice',
    'Surya Teja Joker Idly Rava 30KG',
    'Surya Teja Joker Idly Rava 1KG',
  ];
  String? variety;
  String loadingType = 'Ready Loading';
  String? loadingDate;
  bool loading = false;

  Future<void> pickDate() async {
    final picked = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime(2035), initialDate: DateTime.now());
    if (picked != null) setState(() => loadingDate = DateFormat('yyyy-MM-dd').format(picked));
  }

  Future<void> submit() async {
    final auth = context.read<AuthService>();
    if (party.text.trim().isEmpty || qty.text.trim().isEmpty || price.text.trim().isEmpty || variety == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all order fields.')));
      return;
    }
    if ((num.tryParse(price.text) ?? 0) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid price.')));
      return;
    }
    if (loadingType == 'Future Loading' && loadingDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select future loading date.')));
      return;
    }
    setState(() => loading = true);
    try {
      final comment = loadingType == 'Future Loading' ? 'Future Loading - $loadingDate' : 'Ready Loading';
      await service.createOrder({
        'company_name': auth.companyName ?? '',
        'mobile': auth.mobile ?? '',
        'party_name': party.text.trim(),
        'quantity': qty.text.trim(),
        'order_price': num.tryParse(price.text) ?? 0,
        'variety': variety,
        'comment': comment,
        'loading_type': loadingType,
        'loading_date': loadingType == 'Future Loading' ? loadingDate : null,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order submitted successfully.')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Create Order')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(controller: party, label: 'Party Name'),
            AppTextField(controller: qty, label: 'Quantity', keyboardType: TextInputType.text),
            AppTextField(controller: price, label: 'Price / Quintal', keyboardType: TextInputType.number),
            DropdownButtonFormField<String>(
              value: variety,
              items: varieties.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => variety = v),
              decoration: const InputDecoration(labelText: 'Variety'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: loadingType,
              items: ['Ready Loading', 'Future Loading'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => loadingType = v ?? 'Ready Loading'),
              decoration: const InputDecoration(labelText: 'Loading Type'),
            ),
            if (loadingType == 'Future Loading')
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: OutlinedButton.icon(onPressed: pickDate, icon: const Icon(Icons.calendar_month), label: Text(loadingDate ?? 'Select Loading Date')),
              ),
            ElevatedButton.icon(onPressed: loading ? null : submit, icon: const Icon(Icons.send), label: Text(loading ? 'Submitting...' : 'Submit Order')),
          ],
        ),
      );
}
