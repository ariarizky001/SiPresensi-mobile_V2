import 'package:get/get.dart';
import './storage_service.dart';

class AuthService extends GetxService {
  final _token = RxString('');
  final _isAuthenticated = RxBool(false);

  String get token => _token.value;
  bool get isAuthenticated => _isAuthenticated.value;

  // Set token after successful login
  void setToken(String newToken) {
    _token.value = newToken;
    _isAuthenticated.value = true;
    StorageService.saveToken(newToken);
    print('🔐 Token saved and user authenticated');
  }

  // Clear token on logout
  void clearToken() {
    _token.value = '';
    _isAuthenticated.value = false;
    StorageService.removeToken();
    print('🔐 Token cleared and user logged out');
  }

  // Initialize token from storage
  Future<AuthService> init() async {
    final storedToken = StorageService.getToken();
    final isAuth = StorageService.isAuthenticated;
    
    if (storedToken != null && storedToken.isNotEmpty && isAuth) {
      _token.value = storedToken;
      _isAuthenticated.value = true;
      print('🔐 Token loaded from storage, user is authenticated');
    } else {
      _token.value = '';
      _isAuthenticated.value = false;
      print('🔐 No valid token found in storage, user is not authenticated');
    }
    return this;
  }

  // Check if user is logged in
  bool get isLoggedIn => _isAuthenticated.value && _token.value.isNotEmpty;

  // Logout user
  Future<void> logout() async {
    try {
      // Call logout API if token exists
      if (_token.value.isNotEmpty) {
        // You can add API call to logout here if needed
        print('🔐 Logging out user with token: ${_token.value}');
      }
      
      // Clear local data
      clearToken();
      await StorageService.clearAll();
      
      // Redirect to login
      Get.offAllNamed('/login');
    } catch (e) {
      print('🔐 Error during logout: $e');
      // Still clear local data even if API call fails
      clearToken();
      await StorageService.clearAll();
      Get.offAllNamed('/login');
    }
  }
}
