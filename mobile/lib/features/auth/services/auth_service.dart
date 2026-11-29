import '../../../core/network/api_service.dart';

class AuthService {
  // Register Customer
  static Future<dynamic> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    return await ApiService.post('/api/auth/register', {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    });
  }

  // Login Customer or Admin
  static Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    return await ApiService.post('/api/auth/login', {
      'email': email,
      'password': password,
    });
  }

  // Get Current Authenticated User
  static Future<dynamic> getCurrentUser() async {
    return await ApiService.get('/api/auth/me');
  }

  // Logout
  static Future<void> logout() async {
    await ApiService.removeToken();
  }
}
