import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../../../data/services/leave_request_service.dart';
import '../../../data/models/leave_request_model.dart';

class LeaveRequestController extends GetxController {
  final LeaveRequestService _leaveRequestService = Get.find<LeaveRequestService>();

  // Form fields
  final selectedLeaveType = ''.obs;
  final startDate = ''.obs;
  final endDate = ''.obs;
  final description = ''.obs;
  final selectedFile = Rxn<File>();

  // UI state
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final currentLeaveRequest = Rxn<LeaveRequestModel>();
  final isLoadingCurrent = false.obs;
  final isValidatingOverlap = false.obs;
  
  // Timer untuk pengecekan status berkala
  Timer? _statusCheckTimer;

  // Validation errors
  final formErrors = <String, String?>{}.obs;

  @override
  void onInit() {
    super.onInit();
    // Only load current leave request for submission page
    // History will be loaded separately in history page
    loadCurrentLeaveRequest();
    _startStatusCheckTimer();
  }

  @override
  void onClose() {
    _statusCheckTimer?.cancel();
    super.onClose();
  }

  // Get available leave types
  List<String> get leaveTypes => _leaveRequestService.getLeaveTypes();

  // Set selected leave type
  void setLeaveType(String type) {
    selectedLeaveType.value = type;
    clearFieldError('jenis_pengajuan');
  }

  // Set start date
  void setStartDate(DateTime date) {
    startDate.value = DateFormat('yyyy-MM-dd').format(date);
    clearFieldError('tanggal_mulai');
    
    // If end date is before start date, clear it
    if (endDate.value.isNotEmpty) {
      final endDateTime = DateTime.parse(endDate.value);
      final startDateTime = DateTime.parse(startDate.value);
      if (endDateTime.isBefore(startDateTime)) {
        endDate.value = '';
      }
    }
    
    // Validate overlap when both dates are set
    if (endDate.value.isNotEmpty) {
      _validateOverlapAsync();
    }
  }

  // Set end date
  void setEndDate(DateTime date) {
    endDate.value = DateFormat('yyyy-MM-dd').format(date);
    clearFieldError('tanggal_selesai');
    
    // Validate overlap when both dates are set
    if (startDate.value.isNotEmpty) {
      _validateOverlapAsync();
    }
  }

  // Async validation for overlap
  Future<void> _validateOverlapAsync() async {
    if (startDate.value.isEmpty || endDate.value.isEmpty) return;
    
    try {
      isValidatingOverlap.value = true;
      
      final overlapErrors = await _leaveRequestService.checkOverlappingRequests(
        tanggalMulai: startDate.value,
        tanggalSelesai: endDate.value,
      );
      
      if (overlapErrors.isNotEmpty) {
        formErrors.addAll(overlapErrors);
      } else {
        // Clear overlap errors if no overlap found
        formErrors.remove('tanggal_mulai');
        formErrors.remove('tanggal_selesai');
      }
    } catch (e) {
      print('Error validating overlap: $e'); // Debug log
    } finally {
      isValidatingOverlap.value = false;
    }
  }

  // Set description
  void setDescription(String text) {
    description.value = text;
    clearFieldError('keterangan');
  }

  // Pick file
  Future<void> pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        selectedFile.value = file;
        clearFieldError('bukti_file');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memilih file: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Remove selected file
  void removeFile() {
    selectedFile.value = null;
    clearFieldError('bukti_file');
  }

  // Clear field error
  void clearFieldError(String field) {
    if (formErrors.containsKey(field)) {
      formErrors.remove(field);
    }
  }

  // Clear all errors
  void clearAllErrors() {
    formErrors.clear();
  }

  // Clear form
  void clearForm() {
    selectedLeaveType.value = '';
    startDate.value = '';
    endDate.value = '';
    description.value = '';
    selectedFile.value = null;
    clearAllErrors();
  }

  // Calculate days between dates
  int get calculatedDays {
    if (startDate.value.isEmpty || endDate.value.isEmpty) return 0;
    return _leaveRequestService.calculateDaysBetween(startDate.value, endDate.value);
  }

  // Validate form
  Future<bool> validateForm() async {
    clearAllErrors();
    
    final errors = await _leaveRequestService.validateLeaveRequest(
      jenisPengajuan: selectedLeaveType.value,
      tanggalMulai: startDate.value,
      tanggalSelesai: endDate.value,
      keterangan: description.value,
      buktiFile: selectedFile.value,
    );

    formErrors.addAll(errors);
    return errors.isEmpty;
  }

  // Submit leave request
  Future<void> submitLeaveRequest() async {
    final isValid = await validateForm();
    if (!isValid) {
      Get.snackbar(
        'Error',
        'Mohon perbaiki kesalahan pada form',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isSubmitting.value = true;

      final response = await _leaveRequestService.submitLeaveRequest(
        jenisPengajuan: selectedLeaveType.value,
        tanggalMulai: startDate.value,
        tanggalSelesai: endDate.value,
        keterangan: description.value,
        buktiFile: selectedFile.value,
      );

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
              'Permohonan Berhasil!',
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
                          'Permohonan Anda akan diproses oleh HRD. Status akan diperbarui secara otomatis.',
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
                  clearForm();
                  Get.back(); // Navigate back to previous page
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
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }


  // Load current leave request status
  Future<void> loadCurrentLeaveRequest() async {
    try {
      isLoadingCurrent.value = true;
      final response = await _leaveRequestService.getCurrentLeaveRequest();
      
      if (response.success && response.data != null) {
        currentLeaveRequest.value = response.data;
      } else {
        currentLeaveRequest.value = null;
      }
    } catch (e) {
      print('Error loading current leave request: $e');
      currentLeaveRequest.value = null;
    } finally {
      isLoadingCurrent.value = false;
    }
  }

  // Cancel leave request
  Future<void> cancelLeaveRequest(int id) async {
    try {
      final response = await _leaveRequestService.cancelLeaveRequest(id);
      
      if (response.success) {
        Get.snackbar(
          'Berhasil',
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Reload current leave request
        await loadCurrentLeaveRequest();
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
        'Gagal membatalkan permohonan cuti: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Format date for display
  String formatDateForDisplay(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return dateString;
    }
  }

  // Get status color
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get status icon
  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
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
      print('Checking current leave request status updates...'); // Debug log
      
      // Reload current leave request status
      await loadCurrentLeaveRequest();
      
      print('Current leave request status check completed'); // Debug log
    } catch (e) {
      print('Error checking current leave request status: $e'); // Debug log
    }
  }
}
