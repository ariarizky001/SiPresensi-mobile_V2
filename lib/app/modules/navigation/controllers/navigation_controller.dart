import 'package:get/get.dart';
import '../../../data/services/auth_service.dart';

class NavigationController extends GetxController {
  final currentIndex = 0.obs;
  final AuthService _authService = Get.find<AuthService>();

  @override
  void onInit() {
    super.onInit();
    // Check authentication status when navigation loads
    _checkAuthentication();
  }

  void _checkAuthentication() {
    if (!_authService.isLoggedIn) {
      print('🔐 User not authenticated, redirecting to login');
      Get.offAllNamed('/login');
    } else {
      print('🔐 User authenticated, staying in navigation');
    }
  }

  void changePage(int index) {
    currentIndex.value = index;
  }

  // Method to handle logout
  Future<void> logout() async {
    await _authService.logout();
  }
} 