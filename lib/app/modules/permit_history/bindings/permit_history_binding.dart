import 'package:get/get.dart';
import '../controllers/permit_history_controller.dart';

class PermitHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<PermitHistoryController>(
      PermitHistoryController(),
      permanent: false,
    );
  }
}
