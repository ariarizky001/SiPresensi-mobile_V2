import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LeaveController extends GetxController {
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  final reasonController = TextEditingController();
  final isLoading = false.obs;
  final leaveType = 'Cuti'.obs;

  final leaveTypes = [
    'Cuti',
    'Sakit',
    'Izin',
  ];

  void setLeaveType(String type) {
    leaveType.value = type;
  }

  Future<void> selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      startDate.value = picked;
      if (endDate.value != null && endDate.value!.isBefore(picked)) {
        endDate.value = picked;
      }
    }
  }

  Future<void> selectEndDate(BuildContext context) async {
    if (startDate.value == null) {
      Get.snackbar(
        'Error',
        'Please select start date first',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate.value!,
      firstDate: startDate.value!,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      endDate.value = picked;
    }
  }

  Future<void> submitLeaveRequest() async {
    if (startDate.value == null || endDate.value == null) {
      Get.snackbar(
        'Error',
        'Please select both start and end dates',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (reasonController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a reason for your leave',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;
      // TODO: Implement API call to submit leave request
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call

      Get.snackbar(
        'Success',
        'Leave request submitted successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      // Clear form
      startDate.value = null;
      endDate.value = null;
      reasonController.clear();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to submit leave request',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    reasonController.dispose();
    super.onClose();
  }
}
