import 'package:get/get.dart';
import '../data/services/api_service.dart';
import '../data/services/storage_service.dart';
import '../data/services/location_service.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    // Core Services
    Get.put(StorageService(), permanent: true);
    Get.put(ApiService(), permanent: true);

    // Feature Services
    Get.put(LocationService(), permanent: true);
  }
}
