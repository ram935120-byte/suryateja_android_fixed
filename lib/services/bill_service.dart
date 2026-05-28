import 'package:http/http.dart' as http;
import '../core/api_client.dart';
import '../models/bill_model.dart';

class BillService {
  final api = ApiClient();

  Future<List<BillModel>> getBills({String? companyName, String? date}) async {
    final data = await api.get('/bills', query: {
      if (companyName != null && companyName.isNotEmpty)
        'company_name': companyName,
      if (date != null && date.isNotEmpty)
        'date': date,
    });

    return ((data['bills'] ?? []) as List)
        .map((e) => BillModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<BillModel>> getMediatorBills() => getBills();

  Future<List<BillModel>> upload({
    required String company,
    required String mobile,
    required String date,
    required String number,
    required String notes,
    required String path,
    required String filename,
  }) async {
    final file = await http.MultipartFile.fromPath(
      'billFiles',
      path,
      filename: filename,
    );

    final data = await api.multipart(
      '/bills/upload',
      fields: {
        'company_name': company,
        'mobile': mobile,
        'bill_date': date,
        'bill_number': number,
        'notes': notes,
      },
      files: [file],
    );

    return ((data['bills'] ?? []) as List)
        .map((e) => BillModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}