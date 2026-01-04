import 'package:get/get.dart';
import '../../../data/models/profile_model.dart';
import '../../../data/services/profile_service.dart';
import '../../../modules/login/controllers/login_controller.dart';

class ProfileController extends GetxController {
  final ProfileService _profileService = Get.find<ProfileService>();
  final profile = Rxn<ProfileModel>();
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    ever(profile, (_) => print('Profile updated: ${profile.value?.name}'));
    getProfile();
  }

  Future<void> getProfile() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _profileService.getProfile();
      if (result != null) {
        profile.value = result;
      } else {
        errorMessage.value = 'Failed to load profile';
      }
    } catch (e) {
      print('Error in getProfile: $e');
      errorMessage.value = 'Error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String username,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final success = await _profileService.updateProfile(
        name: name,
        email: email,
        username: username,
      );

      if (success) {
        await getProfile(); // Refresh profile data
        Get.snackbar('Success', 'Profile updated successfully');
        return true;
      } else {
        errorMessage.value = 'Failed to update profile';
        Get.snackbar('Error', 'Failed to update profile');
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Error: ${e.toString()}';
      Get.snackbar('Error', 'An error occurred while updating profile');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final success = await _profileService.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      if (success) {
        Get.snackbar('Success', 'Password updated successfully');
        return true;
      } else {
        errorMessage.value = 'Failed to update password';
        Get.snackbar('Error', 'Failed to update password');
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Error: ${e.toString()}';
      Get.snackbar('Error', 'An error occurred while updating password');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final success = await _profileService.logout();
      
      if (success) {
        // Clear any stored data if needed
        // Create a new instance of LoginController to avoid disposed controller issues
        final loginController = Get.put(LoginController());
        loginController.resetState();
        
        // Navigate to login page
        Get.offAllNamed('/login');
        Get.snackbar('Success', 'Logged out successfully');
      } else {
        errorMessage.value = 'Failed to logout';
        Get.snackbar('Error', 'Failed to logout');
      }
    } catch (e) {
      print('Error in logout: $e');
      errorMessage.value = 'Error: ${e.toString()}';
      Get.snackbar('Error', 'An error occurred while logging out');
    } finally {
      isLoading.value = false;
    }
  }
}
