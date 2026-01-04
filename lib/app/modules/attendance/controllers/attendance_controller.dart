import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import '../../home/controllers/home_controller.dart';
import '../../../data/services/location_service.dart';
import '../../../data/services/attendance_service.dart';
// Office location model no longer needed - validation handled by backend
import '../../../data/models/attendance_model.dart';
import '../../../data/models/leave_request_model.dart';
import 'package:flutter/material.dart';

class AttendanceController extends GetxController {
  final ImagePicker _picker = ImagePicker();
  final isLoading = false.obs;
  final currentPosition = Rxn<Position>();
  final imageFile = Rxn<XFile>();
  final checkInImageFile = Rxn<XFile>(); // Foto untuk absen masuk
  final checkOutImageFile = Rxn<XFile>(); // Foto untuk absen pulang
  final homeController = Get.find<HomeController>();
  final locationError = RxString('');
  final isLoadingLocation = false.obs;
  final isWithinRadius = false.obs;
  // Office locations now handled by backend validation
  final attendanceStatus = RxString('');
  final todayAttendance = Rxn<AttendanceModel>();

  final LocationService _locationService = Get.find<LocationService>();
  final AttendanceService _attendanceService = Get.find<AttendanceService>();

  // Radius validation now handled by backend
  
  // Variables untuk tracking pengajuan cuti aktif
  final activeLeaveRequest = Rxn<LeaveRequestModel>();
  final isAttendanceBlocked = false.obs;
  final blockReason = RxString('');

  // Toleransi keterlambatan dalam menit
  final int _lateToleranceMinutes = 15;

  @override
  void onInit() {
    super.onInit();
    // Clear any existing photos when initializing
    clearAllPhotos();
    // Office locations now handled by backend validation
    _getCurrentLocation();
    _loadTodayAttendance();
    _checkTodayAttendanceHistory();
  }

  @override
  void onClose() {
    clearAllPhotos();
    super.onClose();
  }

  // Clear all photos
  void clearAllPhotos() {
    imageFile.value = null;
    checkInImageFile.value = null;
    checkOutImageFile.value = null;
  }

  // Format time to Indonesian format (HH:mm)
  String formatTimeToIndonesian(String? time) {
    if (time == null || time.isEmpty) return 'Belum Absen';
    try {
      // Handle ISO format (2025-06-03T17:58:29.000000Z)
      if (time.contains('T')) {
        DateTime dateTime = DateTime.parse(time);
        // Adjust to local time zone
        dateTime = dateTime.toLocal();
        return DateFormat('HH:mm').format(dateTime);
      }

      // Handle standard datetime format
      if (time.contains('-')) {
        DateTime dateTime = DateFormat("yyyy-MM-dd HH:mm:ss").parse(time);
        return DateFormat('HH:mm').format(dateTime);
      }

      // Handle time-only format
      DateTime dateTime = DateFormat("HH:mm:ss").parse(time);
      return DateFormat('HH:mm').format(dateTime);
    } catch (e) {
      print('Error formatting time: $e');
      // If all parsing attempts fail, try to extract time part if it exists
      if (time.contains('T')) {
        try {
          var timePart = time.split('T')[1];
          return timePart.split('.')[0].substring(0, 5); // Extract HH:mm
        } catch (e) {
          return time;
        }
      }
      return time;
    }
  }

  Future<void> _loadTodayAttendance() async {
    try {
      final attendance = await _attendanceService.getTodayAttendance();
      if (attendance != null) {
        todayAttendance.value = attendance;
        homeController.checkInTime.value =
            formatTimeToIndonesian(attendance.jamMasuk);
        homeController.checkOutTime.value =
            formatTimeToIndonesian(attendance.jamPulang);
        
        // Update home controller's attendance data
        homeController.todayAttendance.value = attendance;
        
        print('✅ Today attendance loaded: ${attendance.jamMasuk} - ${attendance.jamPulang}');
      } else {
        print('⚠️ No attendance data found for today');
        // Clear home controller data if no attendance
        homeController.todayAttendance.value = null;
        homeController.checkInTime.value = null;
        homeController.checkOutTime.value = null;
      }
    } catch (e) {
      print('❌ Error loading today attendance: $e');
    }
  }

  // Office locations now handled by backend validation
  Future<void> loadOfficeLocations() async {
    // This method is kept for backward compatibility but no longer needed
    // Office location validation is now handled by backend
    print('📍 Office location validation now handled by backend');
  }

  // Fungsi untuk mengecek apakah lokasi dalam radius yang diizinkan menggunakan backend
  Future<bool> _isLocationWithinRadius(Position userPosition) async {
    try {
      print('🔍 Validating location with backend: ${userPosition.latitude}, ${userPosition.longitude}');
      
      final validationResult = await _locationService.validateLocation(
        userPosition.latitude,
        userPosition.longitude,
      );
      
      if (validationResult['success'] == true) {
        final withinRadius = validationResult['within_radius'] ?? false;
        final distanceMeters = validationResult['distance_meters'] ?? 0.0;
        final allowedRadius = validationResult['allowed_radius'] ?? 100;
        
        print('📍 Backend validation result:');
        print('   - Within radius: $withinRadius');
        print('   - Distance: ${distanceMeters.toStringAsFixed(2)}m');
        print('   - Allowed radius: ${allowedRadius}m');
        
        return withinRadius;
      } else {
        print('❌ Backend validation failed: ${validationResult['message']}');
        return false;
      }
    } catch (e) {
      print('❌ Error validating location with backend: $e');
      return false;
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      isLoadingLocation.value = true;
      locationError.value = '';

      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Try to open location settings
        bool opened = await Geolocator.openLocationSettings();
        if (!opened) {
          locationError.value =
              'Mohon aktifkan GPS di pengaturan perangkat Anda.';
          return;
        }
        // Wait a bit for user to enable location
        await Future.delayed(const Duration(seconds: 2));
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          locationError.value =
              'Layanan lokasi masih tidak aktif. Mohon aktifkan GPS Anda.';
          return;
        }
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          locationError.value =
              'Izin lokasi ditolak. Mohon berikan izin lokasi di pengaturan.';
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Try to open app settings
        bool opened = await Geolocator.openAppSettings();
        if (!opened) {
          locationError.value =
              'Izin lokasi ditolak permanen. Mohon berikan izin lokasi di pengaturan perangkat.';
          return;
        }
        return;
      }

      try {
        // Get current position with high accuracy
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 30),
        ).timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('GPS timeout - Lokasi tidak dapat diambil');
          },
        );

        currentPosition.value = position;
        
        // Validate location using backend
        final isWithinRadiusResult = await _isLocationWithinRadius(position);
        isWithinRadius.value = isWithinRadiusResult;

        if (!isWithinRadius.value) {
          locationError.value =
              'Anda berada di luar radius kantor yang diizinkan';
        } else {
          locationError.value = '';
        }
      } catch (e) {
        print('Location error: $e');
        locationError.value =
            'Gagal mendapatkan lokasi. Pastikan GPS aktif dan ada koneksi internet.';
      }
    } catch (e) {
      print('General error: $e');
      locationError.value = 'Terjadi kesalahan saat mengakses lokasi';
    } finally {
      isLoadingLocation.value = false;
    }
  }

  Future<void> refreshLocation() async {
    if (!isLoadingLocation.value) {
      // Office locations are now handled by backend validation
      await _getCurrentLocation();
    }
  }

  // Public method to refresh attendance data
  Future<void> refreshAttendanceData() async {
    await _loadTodayAttendance();
  }

  // Fungsi untuk mengecek apakah dalam rentang waktu absen
  bool _isWithinCheckInTime() {
    // Tidak ada batasan waktu untuk absen masuk
    return true;
  }

  // Fungsi untuk mengecek status keterlambatan
  bool _isLateCheckIn() {
    if (homeController.todaySchedule.value == null || todayAttendance.value == null) {
      print('Debug: Schedule or attendance is null');
      return false;
    }

    final schedule = homeController.todaySchedule.value!;
    final attendance = todayAttendance.value!;

    try {
      // Parse jam masuk dari jadwal (format: "HH:mm")
      final scheduledTime = _parseTime(schedule.jamMasuk);
      print('Debug: Scheduled time: ${schedule.jamMasuk}');
      
      // Parse jam masuk aktual (format: ISO datetime)
      final actualCheckIn = DateTime.parse(attendance.jamMasuk!).toLocal();
      print('Debug: Actual check in time: ${actualCheckIn.toString()}');
      
      // Buat DateTime untuk jadwal di tanggal yang sama dengan absen
      final scheduledDateTime = DateTime(
        actualCheckIn.year,
        actualCheckIn.month,
        actualCheckIn.day,
        scheduledTime.hour,
        scheduledTime.minute,
      );
      print('Debug: Scheduled datetime: ${scheduledDateTime.toString()}');

      // Terlambat jika waktu absen lebih dari waktu jadwal
      final isLate = actualCheckIn.isAfter(scheduledDateTime);
      print('Debug: Is late: $isLate');
      return isLate;
    } catch (e) {
      print('Error checking late status: $e');
      return false;
    }
  }

  // Fungsi untuk mengecek apakah sudah bisa absen pulang
  bool _isWithinCheckOutTime() {
    if (homeController.todaySchedule.value == null) return false;

    final now = DateTime.now();
    final schedule = homeController.todaySchedule.value!;

    // Parse jam pulang dari jadwal
    final checkOutTime = _parseTime(schedule.jamPulang);
    
    // Buat DateTime untuk jam pulang hari ini
    final scheduledCheckOut = DateTime(
      now.year,
      now.month,
      now.day,
      checkOutTime.hour,
      checkOutTime.minute,
    );

    // Hanya bisa absen pulang setelah jam pulang
    return now.isAfter(scheduledCheckOut) || now.isAtSameMomentAs(scheduledCheckOut);
  }

  // Fungsi untuk mengecek apakah sudah absen masuk
  bool _hasCheckedIn() {
    return todayAttendance.value?.jamMasuk != null && todayAttendance.value?.jamMasuk?.isNotEmpty == true;
  }

  // Fungsi untuk mengecek apakah sudah absen pulang
  bool _hasCheckedOut() {
    return todayAttendance.value?.jamPulang != null && todayAttendance.value?.jamPulang?.isNotEmpty == true;
  }

  // Fungsi untuk validasi absen pulang
  String? validateCheckOut() {
    if (_hasCheckedOut()) {
      return 'Anda sudah melakukan absen pulang hari ini';
    }

    if (!_hasCheckedIn()) {
      return 'Anda belum melakukan absen masuk hari ini';
    }
    
    if (!_isWithinCheckOutTime()) {
      final schedule = homeController.todaySchedule.value;
      if (schedule != null) {
        return 'Belum waktunya absen pulang. Absen pulang dapat dilakukan setelah pukul ${schedule.jamPulang}';
      }
      return 'Belum waktunya absen pulang';
    }

    return null;
  }

  // Fungsi untuk validasi absen masuk
  String? validateCheckIn() {
    if (_hasCheckedIn()) {
      return 'Anda sudah melakukan absen masuk hari ini';
    }

    // Tidak ada validasi waktu untuk absen masuk
    return null;
  }

  // Fungsi untuk mendapatkan status absen masuk
  String getCheckInStatus() {
    if (!_hasCheckedIn()) return 'Belum Absen';
    
    if (_isLateCheckIn()) {
      return 'Terlambat';
    }
    
    return 'Tepat Waktu';
  }

  // Fungsi untuk mengecek apakah bisa melakukan absen
  bool canCheckIn() {
    return !_hasCheckedIn();
  }

  bool canCheckOut() {
    // Bisa absen pulang jika:
    // 1. Sudah absen masuk
    // 2. Belum absen pulang
    // 3. Sudah waktunya pulang (sudah melewati jam pulang)
    return _hasCheckedIn() && !_hasCheckedOut() && _isWithinCheckOutTime();
  }

  // Public method untuk mengecek status keterlambatan
  bool isLate() {
    return _isLateCheckIn();
  }

  // Helper untuk parsing waktu dari string "HH:mm"
  DateTime _parseTime(String timeString) {
    final parts = timeString.split(':');
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  // Fungsi untuk mendapatkan status absensi
  String _getAttendanceStatus(DateTime attendanceTime) {
    if (homeController.todaySchedule.value == null) return 'Invalid';

    final schedule = homeController.todaySchedule.value!;
    final checkInTime = _parseTime(schedule.jamMasuk);
    final lateLimit = checkInTime.add(Duration(minutes: _lateToleranceMinutes));

    if (attendanceTime.isBefore(lateLimit)) {
      return 'Tepat Waktu';
    } else {
      return 'Terlambat';
    }
  }

  Future<void> submitAttendance(bool isCheckIn) async {
    // Cek apabila ingin melakukan check-out tapi belum check-in
    if (!isCheckIn && homeController.checkInTime.value == null) {
      Get.snackbar(
        'Error',
        'Anda harus melakukan check-in terlebih dahulu',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Validasi waktu absen
    if (isCheckIn && !_isWithinCheckInTime()) {
      final schedule = homeController.todaySchedule.value;
      if (schedule != null) {
        final earlyCheckIn = _parseTime(schedule.jamMasuk).subtract(const Duration(hours: 1));
          Get.snackbar(
            'Error',
          'Belum waktunya absen masuk. Absen masuk dapat dilakukan mulai ${DateFormat('HH:mm').format(earlyCheckIn)}',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        } else {
          Get.snackbar(
            'Error',
          'Jadwal kerja tidak tersedia',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
        return;
      }

    if (!isCheckIn && !_isWithinCheckOutTime()) {
      final schedule = homeController.todaySchedule.value;
      if (schedule != null) {
        final earlyCheckOut = _parseTime(schedule.jamPulang).subtract(const Duration(minutes: 30));
        Get.snackbar(
          'Error',
          'Belum waktunya absen pulang. Absen pulang dapat dilakukan mulai ${DateFormat('HH:mm').format(earlyCheckOut)}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } else {
      Get.snackbar(
        'Error',
          'Jadwal kerja tidak tersedia',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      }
      return;
    }

    if (imageFile.value == null) {
      Get.snackbar(
        'Error',
        'Mohon ambil foto terlebih dahulu',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Validasi foto sesuai jenis absensi
    final currentImage = getCurrentImageFile(isCheckIn);
    if (currentImage == null) {
      Get.snackbar(
        'Error',
        isCheckIn ? 'Mohon ambil foto untuk absen masuk' : 'Mohon ambil foto untuk absen pulang',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Validasi bahwa foto masuk dan pulang tidak sama
    if (isCheckIn && checkOutImageFile.value != null) {
      if (currentImage.path == checkOutImageFile.value!.path) {
        Get.snackbar(
          'Error',
          'Foto absen masuk tidak boleh sama dengan foto absen pulang',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    } else if (!isCheckIn && checkInImageFile.value != null) {
      if (currentImage.path == checkInImageFile.value!.path) {
        Get.snackbar(
          'Error',
          'Foto absen pulang tidak boleh sama dengan foto absen masuk',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    }

    if (currentPosition.value == null) {
      Get.snackbar(
        'Error',
        'Lokasi tidak tersedia',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (!isWithinRadius.value) {
      Get.snackbar(
        'Error',
        'Anda berada di luar radius kantor',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      final now = DateTime.now();
      final status = _getAttendanceStatus(now);

      // Convert XFile to File using the correct image for the attendance type
      final File photoFile = File(currentImage.path);

      // Optimistic update - immediately update local state before API call completes
      if (isCheckIn) {
        // Create a temporary attendance model with the current time
        final currentTime = DateTime.now().toIso8601String();
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
        
        if (todayAttendance.value == null) {
          // Create new attendance record if none exists
          todayAttendance.value = AttendanceModel(
            id: 0,
            userId: 0,
            tanggal: today,
            jamMasuk: currentTime,
            jamPulang: null,
            status: status,
            lokasiMasuk: "${currentPosition.value!.latitude},${currentPosition.value!.longitude}",
          );
        } else {
          // Update existing record
          todayAttendance.value = AttendanceModel(
            id: todayAttendance.value!.id,
            userId: todayAttendance.value!.userId,
            tanggal: todayAttendance.value!.tanggal,
            jamMasuk: currentTime,
            jamPulang: todayAttendance.value!.jamPulang,
            status: status,
            keterangan: todayAttendance.value!.keterangan,
            lokasiMasuk: "${currentPosition.value!.latitude},${currentPosition.value!.longitude}",
            lokasiPulang: todayAttendance.value!.lokasiPulang,
            fotoMasuk: todayAttendance.value!.fotoMasuk,
            fotoPulang: todayAttendance.value!.fotoPulang,
            createdAt: todayAttendance.value!.createdAt,
            updatedAt: todayAttendance.value!.updatedAt,
            validation: todayAttendance.value!.validation,
          );
        }
        
        // Update home controller immediately
        homeController.checkInTime.value = formatTimeToIndonesian(currentTime);
        attendanceStatus.value = status;
        
        // Also update home controller's attendance data
        homeController.todayAttendance.value = todayAttendance.value;
      }

      // Make the API call
      Map<String, dynamic> result;
      if (isCheckIn) {
        result = await _attendanceService.clockIn(
          photo: photoFile,
          latitude: currentPosition.value!.latitude,
          longitude: currentPosition.value!.longitude,
          status: status,
        );
      } else {
        // For check-out, update local state optimistically
        if (todayAttendance.value != null) {
          final currentTime = DateTime.now().toIso8601String();
          todayAttendance.value = AttendanceModel(
            id: todayAttendance.value!.id,
            userId: todayAttendance.value!.userId,
            tanggal: todayAttendance.value!.tanggal,
            jamMasuk: todayAttendance.value!.jamMasuk,
            jamPulang: currentTime,
            status: todayAttendance.value!.status,
            keterangan: todayAttendance.value!.keterangan,
            lokasiMasuk: todayAttendance.value!.lokasiMasuk,
            lokasiPulang: "${currentPosition.value!.latitude},${currentPosition.value!.longitude}",
            fotoMasuk: todayAttendance.value!.fotoMasuk,
            fotoPulang: todayAttendance.value!.fotoPulang,
            createdAt: todayAttendance.value!.createdAt,
            updatedAt: todayAttendance.value!.updatedAt,
            validation: todayAttendance.value!.validation,
          );
          
          // Update home controller immediately
          homeController.checkOutTime.value = formatTimeToIndonesian(currentTime);
          
          // Also update home controller's attendance data
          homeController.todayAttendance.value = todayAttendance.value;
        }
        
        result = await _attendanceService.clockOut(
          photo: photoFile,
          latitude: currentPosition.value!.latitude,
          longitude: currentPosition.value!.longitude,
        );
      }

      if (result['success']) {
        // Update local state with actual server data
        if (result['data'] != null) {
          todayAttendance.value = result['data'];
          if (isCheckIn) {
            homeController.checkInTime.value =
                formatTimeToIndonesian(todayAttendance.value?.jamMasuk);
            attendanceStatus.value =
                todayAttendance.value?.status ?? status;
          } else {
            homeController.checkOutTime.value =
                formatTimeToIndonesian(todayAttendance.value?.jamPulang);
          }
          
          // Update home controller's attendance data with actual server data
          homeController.todayAttendance.value = todayAttendance.value;
        }

        // Show success alert
        await _showSuccessAlert(isCheckIn, result['message'], status);

        // Clear the image after successful submission
        imageFile.value = null;
        if (isCheckIn) {
          checkInImageFile.value = null;
        } else {
          checkOutImageFile.value = null;
        }
        
        // Return to the previous screen
        Get.back();
        
        // Force refresh the attendance status and monthly summary on the home page
        await Future.wait([
          homeController.loadTodayAttendance(),
          homeController.loadMonthlySummary(),
        ]);
        
        // Refresh current attendance view data
        await _loadTodayAttendance();
      } else {
        // Revert optimistic updates if the API call failed
        await _loadTodayAttendance();
        
        // Show error alert for specific messages
        if (result['message'].toString().toLowerCase().contains('sudah') || 
            result['message'].toString().toLowerCase().contains('already') ||
            result['message'].toString().toLowerCase().contains('sudah absen') ||
            result['message'].toString().toLowerCase().contains('sudah melakukan') ||
            result['message'].toString().toLowerCase().contains('telah')) {
          await _showAlreadyAttendedAlert(result['message']);
        } else {
          Get.snackbar(
            'Error',
            result['message'],
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      // Revert optimistic updates if there was an error
      await _loadTodayAttendance();
      
      Get.snackbar(
        'Error',
        'Gagal melakukan absensi: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
      );

      if (photo != null) {
        // Compress the image before storing
        final compressedPhoto = await _compressImage(photo);
        if (compressedPhoto != null) {
          imageFile.value = compressedPhoto;
        } else {
          // If compression fails, use original photo
        imageFile.value = photo;
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengambil foto',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> retakePhoto() async {
    // Clear current image
    imageFile.value = null;
    // Take new photo
    await takePhoto();
  }

  // Fungsi untuk mengulangi foto sesuai jenis absensi
  Future<void> retakePhotoForAttendance(bool isCheckIn) async {
    // Clear current image for this attendance type
    clearImageForAttendance(isCheckIn);
    // Take new photo
    await takePhotoForAttendance(isCheckIn);
  }

  // Fungsi untuk mendapatkan foto yang sesuai dengan jenis absensi
  XFile? getCurrentImageFile(bool isCheckIn) {
    return isCheckIn ? checkInImageFile.value : checkOutImageFile.value;
  }

  // Fungsi untuk menyimpan foto sesuai jenis absensi
  void saveImageFile(XFile image, bool isCheckIn) {
    if (isCheckIn) {
      checkInImageFile.value = image;
    } else {
      checkOutImageFile.value = image;
    }
    imageFile.value = image; // Untuk tampilan di UI
  }

  // Fungsi untuk mengambil foto dengan jenis absensi
  Future<void> takePhotoForAttendance(bool isCheckIn) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
      );

      if (photo != null) {
        // Compress the image before storing
        final compressedPhoto = await _compressImage(photo);
        if (compressedPhoto != null) {
          saveImageFile(compressedPhoto, isCheckIn);
        } else {
          // If compression fails, use original photo
          saveImageFile(photo, isCheckIn);
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengambil foto',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<XFile?> _compressImage(XFile imageFile) async {
    try {
      final file = File(imageFile.path);
      final bytes = await file.readAsBytes();
      
      // Get file size in KB
      final sizeInKB = bytes.length / 1024;
      print('Original image size: ${sizeInKB.toStringAsFixed(2)} KB');
      
      // If image is already small enough, return original
      if (sizeInKB <= 500) {
        print('Image is already small enough, no compression needed');
        return imageFile;
      }

      // Compress image
      final compressedBytes = await FlutterImageCompress.compressWithList(
        bytes,
        minHeight: 1024,
        minWidth: 1024,
        quality: 70,
        rotate: 0,
      );

      final compressedSizeInKB = compressedBytes.length / 1024;
      print('Compressed image size: ${compressedSizeInKB.toStringAsFixed(2)} KB');

      // Save compressed image to temporary file
      final tempDir = await getTemporaryDirectory();
      final compressedFile = File('${tempDir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await compressedFile.writeAsBytes(compressedBytes);

      return XFile(compressedFile.path);
    } catch (e) {
      print('Error compressing image: $e');
      return null;
    }
  }

  Future<void> _showSuccessAlert(bool isCheckIn, String message, String status) async {
    await Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 28,
            ),
            const SizedBox(width: 8),
            const Text(
              'Absensi Berhasil!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isCheckIn ? 'Absen Masuk' : 'Absen Pulang',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              'Waktu: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: status == 'Tepat Waktu' 
                    ? Colors.green.withOpacity(0.1)
                    : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: status == 'Tepat Waktu' 
                      ? Colors.green.withOpacity(0.3)
                      : Colors.orange.withOpacity(0.3),
                ),
              ),
              child: Text(
                'Status: $status',
                style: TextStyle(
                  fontSize: 12,
                  color: status == 'Tepat Waktu' ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            style: TextButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'OK',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> _showAlreadyAttendedAlert(String message) async {
    await Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: Colors.orange,
              size: 28,
            ),
            const SizedBox(width: 8),
            const Text(
              'Informasi Absensi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Waktu: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            style: TextButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Mengerti',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // Fungsi untuk menginisialisasi foto yang sesuai dengan jenis absensi
  void initializeImageForAttendance(bool isCheckIn) {
    // Clear any existing photos first
    clearAllPhotos();
    imageFile.value = null;
  }

  // Fungsi untuk membersihkan foto sesuai jenis absensi
  void clearImageForAttendance(bool isCheckIn) {
    if (isCheckIn) {
      checkInImageFile.value = null;
    } else {
      checkOutImageFile.value = null;
    }
    imageFile.value = null;
  }

  // Method public untuk mengakses fungsi validasi waktu
  bool isWithinCheckInTime() => _isWithinCheckInTime();
  bool isWithinCheckOutTime() => _isWithinCheckOutTime();
  DateTime parseTime(String timeString) => _parseTime(timeString);

  // Cancel current photo
  void cancelPhoto(bool isCheckIn) {
    imageFile.value = null;
    if (isCheckIn) {
      checkInImageFile.value = null;
    } else {
      checkOutImageFile.value = null;
    }
  }


  // Method public untuk refresh pengecekan riwayat absensi
  Future<void> refreshLeaveRequestCheck() async {
    await _checkTodayAttendanceHistory();
  }

  // Method untuk cek riwayat absensi hari ini
  Future<void> _checkTodayAttendanceHistory() async {
    try {
      print('Checking today attendance history...'); // Debug log
      print('Initial isAttendanceBlocked: ${isAttendanceBlocked.value}'); // Debug log
      
      // Ambil riwayat absensi hari ini
      final todayAttendance = await _attendanceService.getTodayAttendance();
      
      print('Today attendance: $todayAttendance'); // Debug log
      
      if (todayAttendance != null) {
        print('Today attendance status: ${todayAttendance.status}'); // Debug log
        print('Today attendance leave type: ${todayAttendance.leaveType}'); // Debug log
        print('Today attendance leave status: ${todayAttendance.leaveStatus}'); // Debug log
        
        // Cek apakah status absensi hari ini adalah cuti/izin
        final status = todayAttendance.status.toLowerCase();
        final leaveType = todayAttendance.leaveType?.toLowerCase() ?? '';
        
        // List status yang menunjukkan cuti/izin
        final leaveStatuses = ['izin', 'sakit', 'cuti_tahunan', 'cuti_melahirkan', 'cuti_khusus', 'alpha'];
        
        if (leaveStatuses.contains(status) || leaveType.isNotEmpty) {
          // Ada riwayat absensi cuti/izin untuk hari ini
          isAttendanceBlocked.value = true;
          
          // Tentukan alasan blokir berdasarkan status
          String reason = '';
          switch (status) {
            case 'izin':
              reason = 'Anda sudah melakukan absensi izin hari ini';
              break;
            case 'sakit':
              reason = 'Anda sudah melakukan absensi sakit hari ini';
              break;
            case 'cuti_tahunan':
              reason = 'Anda sudah melakukan absensi cuti tahunan hari ini';
              break;
            case 'cuti_melahirkan':
              reason = 'Anda sudah melakukan absensi cuti melahirkan hari ini';
              break;
            case 'cuti_khusus':
              reason = 'Anda sudah melakukan absensi cuti khusus hari ini';
              break;
            case 'alpha':
              reason = 'Anda sudah melakukan absensi alpha hari ini';
              break;
            default:
              if (leaveType.isNotEmpty) {
                reason = 'Anda sudah melakukan absensi $leaveType hari ini';
              } else {
                reason = 'Anda sudah melakukan absensi hari ini';
              }
          }
          
          blockReason.value = reason;
          
          // Simpan info absensi untuk ditampilkan di UI
          activeLeaveRequest.value = LeaveRequestModel(
            id: todayAttendance.id,
            jenisPengajuan: leaveType.isNotEmpty ? leaveType : status,
            tanggalPengajuan: todayAttendance.tanggal,
            tanggalMulai: todayAttendance.tanggal,
            tanggalSelesai: todayAttendance.tanggal,
            jumlahHari: 1,
            keterangan: todayAttendance.keterangan ?? '',
            status: todayAttendance.leaveStatus ?? 'approved',
            statusLabel: todayAttendance.leaveStatus == 'approved' ? 'Disetujui' : 'Pending',
            createdAt: todayAttendance.createdAt?.toIso8601String() ?? '',
          );
          
          print('Attendance blocked due to existing leave attendance: $status'); // Debug log
          print('isAttendanceBlocked set to: ${isAttendanceBlocked.value}'); // Debug log
          return; // Keluar dari method
        } else {
          // Tidak ada riwayat absensi cuti/izin
          print('No leave attendance found for today'); // Debug log
          isAttendanceBlocked.value = false;
          activeLeaveRequest.value = null;
          blockReason.value = '';
        }
      } else {
        // Tidak ada riwayat absensi sama sekali untuk hari ini
        print('No attendance record found for today'); // Debug log
        isAttendanceBlocked.value = false;
        activeLeaveRequest.value = null;
        blockReason.value = '';
      }
    } catch (e) {
      print('Error checking today attendance history: $e'); // Debug log
      print('Error stack trace: ${StackTrace.current}'); // Debug log
      // Jika error, tidak blokir absensi
      activeLeaveRequest.value = null;
      isAttendanceBlocked.value = false;
      blockReason.value = '';
    }
  }

  // Method untuk cek apakah absensi diizinkan
  bool canPerformAttendance() {
    return !isAttendanceBlocked.value;
  }

  // Method untuk mendapatkan alasan blokir
  String getBlockReason() {
    return blockReason.value;
  }

  // Method untuk mendapatkan info pengajuan cuti aktif
  LeaveRequestModel? getActiveLeaveRequest() {
    return activeLeaveRequest.value;
  }

  // Method untuk cek apakah tanggal tertentu sudah ada riwayat absensi cuti/izin
  Future<bool> isDateHasLeaveAttendance(DateTime date) async {
    try {
      final attendanceHistory = await _attendanceService.getAttendanceHistory();
      
      if (attendanceHistory.isNotEmpty) {
        final targetDate = DateTime(date.year, date.month, date.day);
        
        for (final attendance in attendanceHistory) {
          try {
            final attendanceDate = DateTime.parse(attendance.tanggal);
            final attendanceDateOnly = DateTime(attendanceDate.year, attendanceDate.month, attendanceDate.day);
            
            // Cek apakah tanggal target sama dengan tanggal absensi
            if (targetDate.isAtSameMomentAs(attendanceDateOnly)) {
              final status = attendance.status.toLowerCase();
              final leaveType = attendance.leaveType?.toLowerCase() ?? '';
              
              // List status yang menunjukkan cuti/izin
              final leaveStatuses = ['izin', 'sakit', 'cuti_tahunan', 'cuti_melahirkan', 'cuti_khusus', 'alpha'];
              
              if (leaveStatuses.contains(status) || leaveType.isNotEmpty) {
                return true;
              }
            }
          } catch (dateError) {
            print('Error parsing attendance date: $dateError');
            continue;
          }
        }
      }
      
      return false;
    } catch (e) {
      print('Error checking date has leave attendance: $e');
      return false;
    }
  }

  // Method untuk mendapatkan riwayat absensi cuti/izin untuk tanggal tertentu
  Future<List<AttendanceModel>> getLeaveAttendanceForDate(DateTime date) async {
    try {
      final attendanceHistory = await _attendanceService.getAttendanceHistory();
      final List<AttendanceModel> leaveAttendances = [];
      
      if (attendanceHistory.isNotEmpty) {
        final targetDate = DateTime(date.year, date.month, date.day);
        
        for (final attendance in attendanceHistory) {
          try {
            final attendanceDate = DateTime.parse(attendance.tanggal);
            final attendanceDateOnly = DateTime(attendanceDate.year, attendanceDate.month, attendanceDate.day);
            
            // Cek apakah tanggal target sama dengan tanggal absensi
            if (targetDate.isAtSameMomentAs(attendanceDateOnly)) {
              final status = attendance.status.toLowerCase();
              final leaveType = attendance.leaveType?.toLowerCase() ?? '';
              
              // List status yang menunjukkan cuti/izin
              final leaveStatuses = ['izin', 'sakit', 'cuti_tahunan', 'cuti_melahirkan', 'cuti_khusus', 'alpha'];
              
              if (leaveStatuses.contains(status) || leaveType.isNotEmpty) {
                leaveAttendances.add(attendance);
              }
            }
          } catch (dateError) {
            print('Error parsing attendance date: $dateError');
            continue;
          }
        }
      }
      
      return leaveAttendances;
    } catch (e) {
      print('Error getting leave attendance for date: $e');
      return [];
    }
  }
}
