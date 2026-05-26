import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';

class AuthService extends ChangeNotifier {
  final ApiClient api = ApiClient();
  String? role;
  String? token;
  String? mobile;
  String? companyName;
  String? email;

  bool get loggedIn => token != null && role != null;
  bool get isStaff => role == 'staff';
  bool get isMediator => role == 'mediator';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
    role = prefs.getString('role');
    mobile = prefs.getString('mobile');
    companyName = prefs.getString('company_name');
    email = prefs.getString('email');
    notifyListeners();
  }

  Future<void> staffLogin(String userEmail, String password) async {
    final data = await api.post('/auth/staff-login', {'email': userEmail, 'password': password});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', '${data['token']}');
    await prefs.setString('role', 'staff');
    await prefs.setString('email', userEmail);
    await prefs.remove('mobile');
    await prefs.remove('company_name');
    await load();
  }

  Future<void> mediatorLogin(String userMobile, String password) async {
    final data = await api.post('/auth/mediator-login', {'mobile': userMobile, 'password': password});
    final mediator = Map<String, dynamic>.from(data['mediator'] ?? {});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', '${data['token']}');
    await prefs.setString('role', 'mediator');
    await prefs.setString('mobile', '${mediator['mobile'] ?? userMobile}');
    await prefs.setString('company_name', '${mediator['company_name'] ?? ''}');
    await prefs.remove('email');
    await load();
  }

  Future<String> mediatorRegister(String userMobile, String company, String password, String confirm) async {
    final data = await api.post('/auth/mediator-register', {
      'mobile': userMobile,
      'companyName': company,
      'password': password,
      'confirmPassword': confirm,
    });
    return '${data['message'] ?? 'Registration submitted successfully. Please wait for staff approval.'}';
  }

  Future<bool> validateSession() async {
    if (!loggedIn) return false;
    try {
      await api.get('/auth/me');
      return true;
    } catch (_) {
      await logout();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await load();
  }
}
