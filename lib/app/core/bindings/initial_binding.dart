import 'package:get/get.dart';
import '../../data/services/api_service.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/location_service.dart';
import '../../data/services/attendance_service.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/leave_request_service.dart';
import '../../data/services/device_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() async {
    // Register API Service first as it's required by other services
    Get.put(ApiService(), permanent: true);

    // Initialize AuthService and load token
    final authService = await Get.put(AuthService(), permanent: true).init();

    // Initialize all other services as permanent singletons
    Get.put(LocationService(), permanent: true);
    Get.put(AttendanceService(), permanent: true);
    Get.put(ProfileService(), permanent: true);
    Get.put(LeaveRequestService(), permanent: true);
    Get.put(DeviceService(), permanent: true);

    // Check authentication status and redirect accordingly
    if (authService.isLoggedIn) {
      // User is logged in, go to navigation (main app)
      print('🔐 User is authenticated, redirecting to main app');
      Get.offAllNamed('/');
    } else {
      // User is not logged in, go to login
      print('🔐 User is not authenticated, redirecting to login');
      Get.offAllNamed('/login');
    }
  }
}
