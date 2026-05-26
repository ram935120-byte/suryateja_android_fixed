import '../core/api_client.dart';
import '../models/order_model.dart';

class OrderService {
  final api = ApiClient();

  Future<List<OrderModel>> getOrders({String? mobile, String? companyName}) async {
    final data = await api.get('/orders', query: {
      if (mobile != null && mobile.isNotEmpty) 'mobile': mobile,
      if (companyName != null && companyName.isNotEmpty) 'company_name': companyName,
    });
    return ((data['orders'] ?? []) as List).map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<OrderModel>> getMediatorOrders(String mobile) => getOrders(mobile: mobile);

  Future<List<OrderModel>> createOrder(Map<String, dynamic> body) async {
    final data = await api.post('/orders', body);
    return ((data['orders'] ?? []) as List).map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> updateStatus(dynamic id, String status, String comment) =>
      api.patch('/orders/$id/status', {'status': status, 'staff_comment': comment});

  Future<void> mediatorUpdate(dynamic id, String comment) =>
      api.patch('/orders/$id/mediator-update', {'comment': comment});

  Future<List<OrderModel>> loadingSheet(String date) async {
    final data = await api.get('/orders/loading-sheet', query: {'date': date});
    return ((data['orders'] ?? []) as List).map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<OrderModel>> dailySales(String date) async {
    final data = await api.get('/orders/daily-sales', query: {'date': date});
    return ((data['orders'] ?? []) as List).map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> addLoading(dynamic id, String date) =>
      api.patch('/orders/$id/loading/add', {'loading_sheet_date': date});

  Future<void> removeLoading(dynamic id) => api.patch('/orders/$id/loading/remove', {});
}
