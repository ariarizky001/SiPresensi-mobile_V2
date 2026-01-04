import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/attendance_controller.dart';

class AttendanceCheckView extends GetView<AttendanceController> {
  final bool isCheckIn;

  const AttendanceCheckView({
    Key? key,
    required this.isCheckIn,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Validate attendance conditions
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Check for active leave request first
      await controller.refreshLeaveRequestCheck();
      
      if (controller.isAttendanceBlocked.value) {
        Get.dialog(
          AlertDialog(
            title: const Text('Absensi Diblokir'),
            content: Text(controller.getBlockReason()),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back(); // Close dialog
                  Get.back(); // Navigate back to attendance page
                },
                child: const Text('OK'),
              ),
            ],
          ),
          barrierDismissible: false,
        );
        return;
      }
      
      String? validationError;
      if (isCheckIn) {
        validationError = controller.validateCheckIn();
      } else {
        validationError = controller.validateCheckOut();
      }

      if (validationError != null) {
        Get.dialog(
          AlertDialog(
            title: Text(isCheckIn ? 'Tidak Dapat Absen Masuk' : 'Tidak Dapat Absen Pulang'),
            content: Text(validationError),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back(); // Close dialog
                  Get.back(); // Navigate back to attendance page
                },
                child: const Text('OK'),
              ),
            ],
          ),
          barrierDismissible: false,
        );
      } else {
        // Initialize image for current attendance type and clear any existing photos
        controller.clearAllPhotos(); // Clear all photos first
        controller.initializeImageForAttendance(isCheckIn);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(isCheckIn ? 'Absen Masuk' : 'Absen Pulang'),
      ),
      body: Column(
        children: [
          // Main content in scrollable area
          Expanded(
            child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                    // Status info row at the top
                    _buildStatusInfoRow(),
                    const SizedBox(height: 16),
                    
              // Camera Preview Card
              Card(
                child: Container(
                        height: 350, // Reduced height
                        padding: const EdgeInsets.all(12), // Reduced padding
                  child: Column(
                    children: [
                      // Status foto
                      Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: isCheckIn ? Colors.blue.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCheckIn ? Colors.blue.withOpacity(0.3) : Colors.green.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.camera_alt,
                                    size: 14,
                              color: isCheckIn ? Colors.blue : Colors.green,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isCheckIn ? 'Foto Absen Masuk' : 'Foto Absen Pulang',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isCheckIn ? Colors.blue : Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                            const SizedBox(height: 8),
                      // Preview foto
                      Expanded(
                        child: Obx(
                          () => controller.imageFile.value != null
                              ? Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        File(controller.imageFile.value!.path),
                                        fit: BoxFit.cover,
                                              width: double.infinity,
                                      ),
                                    ),
                                    // Cancel button
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Material(
                                        color: Colors.black.withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(20),
                                        child: InkWell(
                                          onTap: () => controller.cancelPhoto(isCheckIn),
                                          borderRadius: BorderRadius.circular(20),
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            child: const Icon(
                                              Icons.close,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.camera_alt,
                                        size: 48,
                                        color: Colors.grey[400],
                                      ),
                                            const SizedBox(height: 12),
                                      Text(
                                        isCheckIn ? 'Ambil Foto Selfie Masuk' : 'Ambil Foto Selfie Pulang',
                                        style: TextStyle(
                                                fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                            const SizedBox(height: 6),
                                      Text(
                                              'Pastikan wajah terlihat jelas',
                                        style: TextStyle(
                                                fontSize: 12,
                                          color: Colors.grey[500],
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
                  ],
                ),
              ),
            ),
          ),
          
          // Fixed bottom action area
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Obx(
              () => Row(
                    children: [
                  // Photo button or Retake button
                  Expanded(
                    flex: 1,
                    child: controller.imageFile.value == null
                        ? ElevatedButton.icon(
                            onPressed: () => controller.takePhotoForAttendance(isCheckIn),
                            icon: const Icon(Icons.camera_alt, size: 16),
                            label: const Text('Ambil Foto'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              backgroundColor: Colors.blue,
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: () => controller.retakePhotoForAttendance(isCheckIn),
                            icon: const Icon(Icons.refresh, size: 16),
                            label: const Text('Ulangi'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  
                  // Submit button
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: (controller.imageFile.value == null || 
                                controller.isLoading.value ||
                                (isCheckIn && !controller.isWithinCheckInTime()) ||
                                (!isCheckIn && !controller.isWithinCheckOutTime()))
                        ? null
                        : () => controller.submitAttendance(isCheckIn),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: isCheckIn ? Colors.green : Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: controller.isLoading.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              controller.imageFile.value == null
                                  ? 'Ambil Foto Dulu'
                                  : (isCheckIn
                                      ? 'Submit Absen Masuk'
                                      : 'Submit Absen Pulang'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Combined status info row (location + time)
  Widget _buildStatusInfoRow() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Location status
                      Obx(
                        () {
                          if (controller.isLoadingLocation.value) {
                            return const Row(
                              children: [
                                SizedBox(
                        height: 16,
                        width: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Memuat lokasi...',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            );
                          }

                            return Row(
                              children: [
                                Icon(
                                  controller.isWithinRadius.value 
                                      ? Icons.check_circle 
                                      : Icons.cancel,
                                  color: controller.isWithinRadius.value 
                                      ? Colors.green 
                                      : Colors.red,
                      size: 16,
                                ),
                    const SizedBox(width: 6),
                                Text(
                                  controller.isWithinRadius.value
                                      ? 'Berada dalam radius'
                                      : 'Di luar radius kantor',
                                  style: TextStyle(
                                    color: controller.isWithinRadius.value 
                                        ? Colors.green 
                                        : Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                          );
                        },
                      ),
            const Divider(height: 16),
            
            // Time info
                      Obx(() {
                        final schedule = controller.homeController.todaySchedule.value;
                        if (schedule == null) {
                return const Text(
                            'Jadwal kerja tidak tersedia',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                          );
                        }

                        if (isCheckIn) {
                          final isWithinTime = controller.isWithinCheckInTime();
                return Row(
                            children: [
                    Icon(
                      Icons.access_time,
                      color: isWithinTime ? Colors.green : Colors.orange,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                              Text(
                                'Jam Kerja: ${schedule.jamMasuk}',
                                style: TextStyle(
                        fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                    const Spacer(),
                              Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isWithinTime 
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: isWithinTime 
                                        ? Colors.green.withOpacity(0.3)
                                        : Colors.orange.withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                        isWithinTime ? 'Dapat Absen' : 'Belum Waktunya',
                                  style: TextStyle(
                          fontSize: 10,
                                    color: isWithinTime ? Colors.green : Colors.orange,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else {
                          final isWithinTime = controller.isWithinCheckOutTime();
                return Row(
                            children: [
                    Icon(
                      Icons.access_time,
                      color: isWithinTime ? Colors.green : Colors.orange,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                              Text(
                                'Jam Pulang: ${schedule.jamPulang}',
                                style: TextStyle(
                        fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                    const Spacer(),
                              Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isWithinTime 
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: isWithinTime 
                                        ? Colors.green.withOpacity(0.3)
                                        : Colors.orange.withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                        isWithinTime ? 'Dapat Absen' : 'Belum Waktunya',
                                  style: TextStyle(
                          fontSize: 10,
                                    color: isWithinTime ? Colors.green : Colors.orange,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                      }),
                    ],
        ),
      ),
    );
  }
}





