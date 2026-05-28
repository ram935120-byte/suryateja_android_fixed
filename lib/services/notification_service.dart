import 'package:firebase_messaging/firebase_messaging.dart';

import '../core/api_client.dart';
import '../models/notification_model.dart';

class NotificationService {
  final api = ApiClient();
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<List<NotificationModel>> getNotifications() async {
    final data = await api.get('/notifications');

    return ((data['notifications'] ?? []) as List)
        .map(
          (e) => NotificationModel.fromJson(
            Map<String, dynamic>.from(e),
          ),
        )
        .toList();
  }

  Future<void> markStatus(dynamic id, String status) {
    return api.patch('/notifications/$id/status', {
      'status': status,
    });
  }

  Future<void> enableForStaff() async {
    await _messaging.requestPermission();

    final token = await _messaging.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Failed to get Firebase token');
    }

    await api.post('/notifications/tokens', {
      'user_role': 'staff',
      'mobile': '',
      'company_name': 'Suryateja Staff',
      'fcm_token': token,
      'platform': 'android',
    });
  }

  Future<void> enableForMediator({
    required String mobile,
    required String companyName,
  }) async {
    await _messaging.requestPermission();

    final token = await _messaging.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Failed to get Firebase token');
    }

    await api.post('/notifications/tokens', {
      'user_role': 'mediator',
      'mobile': mobile,
      'company_name': companyName,
      'fcm_token': token,
      'platform': 'android',
    });
  }
}