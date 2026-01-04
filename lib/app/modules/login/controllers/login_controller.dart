import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/storage_service.dart';
import '../../../data/services/auth_service.dart';

class LoginController extends GetxController {
  late TextEditingController usernameController;
  late TextEditingController passwordController;
  final isLoading = false.obs;
  final isPasswordVisible = false.obs;
  final ApiService _apiService = Get.find<ApiService>();

  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
  }

  void _initializeControllers() {
    usernameController = TextEditingController();
    passwordController = TextEditingController();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void clearInputs() {
    if (Get.context != null) {
      usernameController.clear();
      passwordController.clear();
    }
  }

  void resetState() {
    // Create new controllers instead of trying to clear existing ones
    _disposeControllers();
    _initializeControllers();
    isLoading.value = false;
    isPasswordVisible.value = false;
  }

  Future<void> login() async {
    print('🔐 LOGIN STARTED - Username: ${usernameController.text}');
    
    if (!Get.context!.mounted) return;
    
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      print('❌ LOGIN FAILED - Empty fields');
      Get.snackbar(
        'Error',
        'Please fill in all fields',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;
      update();

      final response = await _apiService.login(
        usernameController.text,
        passwordController.text,
      );

      if (!Get.context!.mounted) return;

      if (response.success && response.accessToken.isNotEmpty && response.user != null) {
        print('✅ LOGIN SUCCESS');
        print('📱 Device IMEI: ${response.user!.isLocked ? "LOCKED" : "UNLOCKED"}');
        print('👤 User: ${response.user!.name} (${response.user!.username})');
        print('🔑 Token: ${response.accessToken}');
        print('💾 Saving data...');
        
        await StorageService.saveToken(response.accessToken);
        await StorageService.saveUser(response.user!);
        Get.find<AuthService>().setToken(response.accessToken);
        
        clearInputs();
        _disposeControllers();
        await Get.offAllNamed(Routes.NAVIGATION);

        Get.snackbar(
          'Success',
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        print('🎉 LOGIN COMPLETED - Navigated to main screen');
      } else {
        print('❌ LOGIN FAILED - ${response.message}');
        
        // Handle device conflict specifically
        if (response.message.contains('perangkat lain')) {
          print('⚠️ DEVICE CONFLICT - Account used on another device');
          _showDeviceConflictDialog(response.message);
        } else {
          Get.snackbar(
            'Error',
            response.message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      print('💥 LOGIN EXCEPTION - $e');
      
      if (!Get.context!.mounted) return;
      
      Get.snackbar(
        'Error',
        'Login failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      if (Get.context!.mounted) {
        isLoading.value = false;
        update();
      }
    }
  }

  void _showDeviceConflictDialog(String message) {
    Get.dialog(
      AlertDialog(
        title: const Text('Device Terikat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 16),
            const Text(
              'Apakah Anda ingin meminta admin untuk mereset device binding?',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _showRequestResetDialog();
            },
            child: const Text('Minta Reset'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showRequestResetDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Request Reset Device'),
        content: const Text(
          'Permintaan reset device telah dikirim ke admin. '
          'Silakan hubungi admin untuk proses lebih lanjut.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _disposeControllers() {
    try {
      usernameController.dispose();
      passwordController.dispose();
    } catch (e) {
      // Ignore disposal errors
    }
  }

  @override
  void onClose() {
    _disposeControllers();
    super.onClose();
  }
}
