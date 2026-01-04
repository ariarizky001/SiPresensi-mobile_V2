import 'package:get/get.dart';
import '../../../data/models/jamkerja_model.dart';
import '../../../data/services/jamkerja_service.dart';

class ScheduleController extends GetxController {
  final jamKerjaList = <JamKerjaModel>[].obs;
  final isLoading = false.obs;
  final currentDay = ''.obs;

  @override
  void onInit() {
    super.onInit();
    currentDay.value = JamKerjaService.getCurrentDayName();
    loadJamKerja();
  }

  Future<void> loadJamKerja() async {
    try {
      isLoading.value = true;
      final result = await JamKerjaService.getJamKerja();
      jamKerjaList.assignAll(result);
    } catch (e) {
      print('Error loading jam kerja: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
