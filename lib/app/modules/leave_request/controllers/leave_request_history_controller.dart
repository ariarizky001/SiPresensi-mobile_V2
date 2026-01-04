import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/leave_request_service.dart';
import '../../../data/models/leave_request_model.dart';

class LeaveRequestHistoryController extends GetxController {
  late final LeaveRequestService _leaveRequestService;

  // UI state
  final leaveRequests = <LeaveRequestModel>[].obs;
  final isLoadingRequests = false.obs;
  
  // Timer untuk pengecekan status berkala
  Timer? _statusCheckTimer;

  @override
  void onInit() {
    super.onInit();
    print('🚀 LeaveRequestHistoryController initialized');
    _leaveRequestService = Get.find<LeaveRequestService>();
    loadLeaveRequests();
    _startStatusCheckTimer();
  }

  @override
  void onClose() {
    _statusCheckTimer?.cancel();
    super.onClose();
  }

  // Load leave requests
  Future<void> loadLeaveRequests() async {
    try {
      isLoadingRequests.value = true;
      final response = await _leaveRequestService.getUserLeaveRequests();
      
      print('History Controller received response: success=${response.success}, dataCount=${response.data.length}'); // Debug log
      
      if (response.success) {
        leaveRequests.assignAll(response.data);
        print('History Controller updated leaveRequests: ${leaveRequests.length} items'); // Debug log
      } else {
        print('History Controller received error: ${response.message}'); // Debug log
        // Clear existing data for error cases
        leaveRequests.clear();
        
        // Only show snackbar for non-404 errors (404 means no data found, which is normal)
        if (!response.message.toLowerCase().contains('tidak ditemukan')) {
          Get.snackbar(
            'Error',
            response.message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      print('History Controller caught exception: $e'); // Debug log
      Get.snackbar(
        'Error',
        'Gagal memuat data permohonan cuti: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingRequests.value = false;
    }
  }

  // Start timer untuk pengecekan status berkala
  void _startStatusCheckTimer() {
    _statusCheckTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      _checkLeaveRequestStatusUpdates();
    });
  }

  // Cek update status pengajuan cuti/izin
  Future<void> _checkLeaveRequestStatusUpdates() async {
    try {
      print('Checking leave request status updates...'); // Debug log
      
      // Cek apakah ada pengajuan yang masih pending
      final hasPendingRequests = leaveRequests.any((request) => 
          request.status.toLowerCase() == 'pending');
      
      if (hasPendingRequests) {
        await _leaveRequestService.checkAndUpdateLeaveRequestStatus();
        
        // Reload data setelah pengecekan
        await loadLeaveRequests();
        
        print('Leave request status check completed'); // Debug log
      }
    } catch (e) {
      print('Error checking leave request status: $e'); // Debug log
    }
  }

  // Manual refresh untuk pengecekan status
  Future<void> refreshLeaveRequestStatus() async {
    try {
      await _checkLeaveRequestStatusUpdates();
      
      // Show success popup dialog
      Get.dialog(
        AlertDialog(
          icon: const Icon(
            Icons.refresh,
            color: Colors.blue,
            size: 64,
          ),
          title: const Text(
            'Status Diperbarui!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Status pengajuan cuti/izin telah diperbarui',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Status akan diperbarui otomatis setiap 5 menit. Anda juga dapat refresh manual.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Get.back(); // Close dialog
              },
              child: const Text(
                'OK',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
          ],
        ),
        barrierDismissible: false,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memperbarui status pengajuan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Helper methods for UI
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'pending':
        return Icons.pending;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String formatDateForDisplay(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  // Cancel leave request
  Future<void> cancelLeaveRequest(int id) async {
    try {
      final response = await _leaveRequestService.cancelLeaveRequest(id);
      
      if (response.success) {
        // Show success popup dialog
        Get.dialog(
          AlertDialog(
            icon: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 64,
            ),
            title: const Text(
              'Pembatalan Berhasil!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  response.message,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.green, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Permohonan cuti telah dibatalkan. Anda dapat mengajukan permohonan baru kapan saja.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back(); // Close dialog
                  loadLeaveRequests(); // Reload requests
                },
                child: const Text(
                  'OK',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
          barrierDismissible: false,
        );
      } else {
        Get.snackbar(
          'Error',
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal membatalkan permohonan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
