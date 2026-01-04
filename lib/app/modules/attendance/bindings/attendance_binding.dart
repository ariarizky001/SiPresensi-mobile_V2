import 'package:get/get.dart';
import '../controllers/attendance_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../../data/services/location_service.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/attendance_service.dart';

class AttendanceBinding extends Bindings {
  @override
  void dependencies() {
    // Make sure HomeController is available
    if (!Get.isRegistered<HomeController>()) {
      Get.put<HomeController>(HomeController(), permanent: true);
    }

    // Initialize services first
    if (!Get.isRegistered<ApiService>()) {
      Get.put<ApiService>(ApiService(), permanent: true);
    }

    // Initialize LocationService
    if (!Get.isRegistered<LocationService>()) {
      Get.put<LocationService>(LocationService(), permanent: true);
    }

    // Initialize AttendanceService
    if (!Get.isRegistered<AttendanceService>()) {
      Get.put<AttendanceService>(AttendanceService(), permanent: true);
    }

    // Then create and register AttendanceController
    Get.put<AttendanceController>(
      AttendanceController(),
      permanent: true,
    );
  }
}
