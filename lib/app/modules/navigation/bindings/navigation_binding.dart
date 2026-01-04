import 'package:get/get.dart';
import '../controllers/navigation_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../attendance/controllers/attendance_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../../data/services/location_service.dart';
import '../../../data/services/attendance_service.dart';
import '../../../data/services/profile_service.dart';

class NavigationBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure all services are available
    if (!Get.isRegistered<LocationService>()) {
      Get.put(LocationService(), permanent: true);
    }
    if (!Get.isRegistered<AttendanceService>()) {
      Get.put(AttendanceService(), permanent: true);
    }
    if (!Get.isRegistered<ProfileService>()) {
      Get.put(ProfileService(), permanent: true);
    }

    // Navigation Controller
    Get.lazyPut<NavigationController>(
      () => NavigationController(),
    );

    // Home Controller
    Get.lazyPut<HomeController>(
      () => HomeController(),
    );

    // Attendance Controller
    Get.lazyPut<AttendanceController>(
      () => AttendanceController(),
    );

    // Profile Controller
    Get.lazyPut<ProfileController>(
      () => ProfileController(),
    );
  }
} 