import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:intl/intl.dart';

import '../../models/mediator_model.dart';
import '../../services/bill_service.dart';
import '../../services/mediator_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/loading_widget.dart';

class BillUploadScreen extends StatefulWidget {
  const BillUploadScreen({super.key});

  @override
  State<BillUploadScreen> createState() => _BillUploadScreenState();
}

class _BillUploadScreenState extends State<BillUploadScreen> {
  final _dateController = TextEditingController(
    text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
  );
  final _billNumberController = TextEditingController();
  final _notesController = TextEditingController();

  List<MediatorModel> mediators = [];
  MediatorModel? selectedMediator;
  XFile? selectedFile;

  bool loading = true;
  bool uploading = false;

  @override
  void initState() {
    super.initState();
    _loadMediators();
  }

  Future<void> _loadMediators() async {
    try {
      final result = await MediatorService().getMediators();
      if (!mounted) return;

      setState(() {
        mediators = result;
        selectedMediator = result.isNotEmpty ? result.first : null;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load companies: $e')),
      );
    }
  }

Future<void> _pickFile() async {
  final file = await openFile();

  if (file == null) return;

  final name = file.name.toLowerCase();
  final allowed = name.endsWith('.pdf') ||
      name.endsWith('.jpg') ||
      name.endsWith('.jpeg') ||
      name.endsWith('.png');

  if (!allowed) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Only PDF, JPG, JPEG, PNG files are allowed.')),
    );
    return;
  }

  setState(() => selectedFile = file);
}

  Future<void> _uploadBill() async {
    if (selectedMediator == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select company')),
      );
      return;
    }

    if (selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select bill file')),
      );
      return;
    }

    if (_dateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter bill date')),
      );
      return;
    }

    setState(() => uploading = true);

    try {
      await BillService().upload(
        company: selectedMediator!.companyName,
        mobile: selectedMediator!.mobile,
        date: _dateController.text.trim(),
        number: _billNumberController.text.trim(),
        notes: _notesController.text.trim(),
        path: selectedFile!.path,
        filename: selectedFile!.name,
      );

      if (!mounted) return;

      setState(() {
        selectedFile = null;
        _billNumberController.clear();
        _notesController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bill uploaded successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bill upload failed: $e')),
      );
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _billNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bill Upload')),
        body: const LoadingWidget(),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Bill Upload')),
      body: RefreshIndicator(
        onRefresh: _loadMediators,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<MediatorModel>(
              value: selectedMediator,
              items: mediators.map((m) {
                return DropdownMenuItem<MediatorModel>(
                  value: m,
                  child: Text(m.companyName),
                );
              }).toList(),
              onChanged: uploading
                  ? null
                  : (value) {
                      setState(() => selectedMediator = value);
                    },
              decoration: const InputDecoration(
                labelText: 'Select Company',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            AppTextField(
              controller: _dateController,
              label: 'Bill Date YYYY-MM-DD',
            ),

            AppTextField(
              controller: _billNumberController,
              label: 'Bill Number / Reference',
            ),

            AppTextField(
              controller: _notesController,
              label: 'Bill Notes',
              maxLines: 3,
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: uploading ? null : _pickFile,
              icon: const Icon(Icons.attach_file),
              label: Text(
                selectedFile == null
                    ? 'Pick PDF / JPG / PNG'
                    : selectedFile!.name,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: uploading ? null : _uploadBill,
              icon: const Icon(Icons.cloud_upload),
              label: Text(uploading ? 'Uploading...' : 'Upload Bill'),
            ),
          ],
        ),
      ),
    );
  }
}