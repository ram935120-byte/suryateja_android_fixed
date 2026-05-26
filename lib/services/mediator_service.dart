import '../core/api_client.dart';
import '../models/mediator_model.dart';

class MediatorService {
  final api = ApiClient();

  Future<List<MediatorModel>> getMediators() async {
    final data = await api.get('/mediators');
    return ((data['mediators'] ?? []) as List).map((e) => MediatorModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> approve(String mobile) => api.patch('/mediators/$mobile/approve', {});
  Future<void> reject(String mobile) => api.patch('/mediators/$mobile/reject', {});
  Future<void> rateAccess(String mobile, bool value) => api.patch('/mediators/$mobile/rate-access', {'can_view_rates': value});
  Future<void> resetPassword(String mobile, String password) => api.patch('/mediators/$mobile/reset-password', {'password': password});
  Future<void> updateVerification(String mobile, String status, String notes) => api.patch('/mediators/$mobile/verification', {
        'verification_status': status,
        'verification_notes': notes,
      });
}
