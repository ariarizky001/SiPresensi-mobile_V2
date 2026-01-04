import 'package:get/get.dart';
import '../controllers/leave_request_controller.dart';
import '../controllers/leave_request_history_controller.dart';
import '../../../data/services/leave_request_service.dart';

class LeaveRequestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeaveRequestService>(() => LeaveRequestService());
    Get.lazyPut<LeaveRequestController>(() => LeaveRequestController());
    Get.lazyPut<LeaveRequestHistoryController>(() => LeaveRequestHistoryController());
  }
}
