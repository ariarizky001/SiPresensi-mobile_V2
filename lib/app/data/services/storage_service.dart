import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../models/login_response_model.dart';

class StorageService {
  static final _storage = GetStorage();
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _isAuthenticatedKey = 'is_authenticated';

  // Token methods
  static Future<void> saveToken(String token) async {
    await _storage.write(_tokenKey, token);
    await _storage.write(_isAuthenticatedKey, true);
  }

  static String? getToken() {
    return _storage.read<String>(_tokenKey);
  }

  static Future<void> removeToken() async {
    await _storage.remove(_tokenKey);
    await _storage.remove(_isAuthenticatedKey);
  }

  // Authentication status methods
  static bool get isAuthenticated {
    final token = getToken();
    final authStatus = _storage.read<bool>(_isAuthenticatedKey) ?? false;
    return token != null && token.isNotEmpty && authStatus;
  }

  static Future<void> setAuthenticated(bool status) async {
    await _storage.write(_isAuthenticatedKey, status);
  }

  // User data methods
  static Future<void> saveUser(UserData user) async {
    final userData = {
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'username': user.username,
      'email_verified_at': user.emailVerifiedAt,
      'role': user.role,
      'created_at': user.createdAt,
      'updated_at': user.updatedAt,
    };
    await _storage.write(_userKey, jsonEncode(userData));
  }

  static UserData? getUser() {
    final userStr = _storage.read<String>(_userKey);
    if (userStr != null) {
      final userData = jsonDecode(userStr);
      return UserData.fromJson(userData);
    }
    return null;
  }

  static Future<void> removeUser() async {
    await _storage.remove(_userKey);
  }

  // Clear all data on logout
  static Future<void> clearAll() async {
    await _storage.erase();
  }
}
