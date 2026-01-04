import 'package:get/get.dart';
import '../../../data/models/permit_history_model.dart';

class PermitHistoryController extends GetxController {
  final isLoading = false.obs;
  final permitList = <PermitHistoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadPermitHistory();
  }

  Future<void> loadPermitHistory() async {
    try {
      isLoading.value = true;
      // TODO: Implement API call to get actual permit history data
      await Future.delayed(const Duration(seconds: 1));
      // Data will be populated from API later
    } catch (e) {
      print('Error loading permit history: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
