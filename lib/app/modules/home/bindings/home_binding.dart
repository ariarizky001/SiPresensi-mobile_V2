import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../../data/services/profile_service.dart';
import '../../../data/services/location_service.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/attendance_service.dart';
import '../../attendance/controllers/attendance_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Register services first
    Get.put<ApiService>(ApiService(), permanent: true);
    Get.put<ProfileService>(ProfileService(), permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
    Get.put<AttendanceService>(AttendanceService(), permanent: true);

    // Register HomeController first as it's needed by other controllers
    Get.put<HomeController>(
      HomeController(),
      permanent: true,
    );

    // Make sure HomeController is initialized before creating AttendanceController
    Get.put<AttendanceController>(
      AttendanceController(),
      permanent: true,
    );
  }
}
