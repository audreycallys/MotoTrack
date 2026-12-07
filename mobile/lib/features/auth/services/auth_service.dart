import '../../../core/network/api_service.dart';
import '../models/user_model.dart';

class AuthService {
  // REGISTER CUSTOMER
  static Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final response = await ApiService.post('/api/auth/register', {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    });

    return UserModel.fromJson(response['data']['user']);
  }

  // LOGIN CUSTOMER OR ADMIN
  static Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post('/api/auth/login', {
      'email': email,
      'password': password,
    });

    final data = response['data'];
    final token = data['token'] as String;

    final user = UserModel.fromJson(data['user']);

    if (!user.isAdmin && !user.isCustomer) {
      throw Exception('Invalid user role');
    }

    await ApiService.saveToken(token);

    return user;
  }

  // GET CURRENT USER
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await ApiService.get('/api/auth/me');

    return Map<String, dynamic>.from(response['data']);
  }

  // CHANGE PASSWORD
  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await ApiService.patch('/api/auth/change-password', {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }

  // GET SAVED TOKEN
  static Future<String?> getToken() async {
    return await ApiService.getToken();
  }

  // LOGOUT
  static Future<void> logout() async {
    await ApiService.removeToken();
  }
}
