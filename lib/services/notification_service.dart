import '../core/api_client.dart';
import '../models/notification_model.dart';

class NotificationService {
  final api = ApiClient();

  Future<List<NotificationModel>> getNotifications() async {
    final data = await api.get('/notifications');
    return ((data['notifications'] ?? []) as List)
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> markStatus(dynamic id, String status) => api.patch('/notifications/$id/status', {'status': status});
}
