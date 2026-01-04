import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../../../data/services/profile_service.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize ProfileService first
    Get.put<ProfileService>(
      ProfileService(),
      permanent: true,
    );

    // Then initialize ProfileController which depends on ProfileService
    Get.lazyPut<ProfileController>(
      () => ProfileController(),
    );
  }
}
