import 'package:get/get.dart';
import '../../../data/models/profile_model.dart';
import '../../../data/models/jamkerja_model.dart';
import '../../../data/models/attendance_recap_model.dart';
import '../../../data/services/profile_service.dart';
import '../../../data/services/jamkerja_service.dart';
import '../../../routes/app_routes.dart' as routes;
import '../../../data/services/api_service.dart';
import '../../../data/models/attendance_summary_model.dart';
import '../../../data/services/attendance_service.dart';
import '../../../data/models/attendance_model.dart' as attendance;
import 'dart:convert';
import 'package:intl/intl.dart';

// import '../../../routes/app_routes.dart';


class HomeController extends GetxController {
  final currentIndex = 0.obs;
  final profile = Rxn<ProfileModel>();
  final jamKerjaList = <JamKerjaModel>[].obs;
  final todaySchedule = Rxn<JamKerjaModel>();
  final currentDay = ''.obs;
  final isLoadingJamKerja = false.obs;
  final attendanceRecap = Rxn<AttendanceRecapModel>();
  final ApiService _apiService = Get.find<ApiService>();
  final monthlySummary = Rxn<AttendanceSummary>();
  final isLoading = false.obs;

  // Attendance Recap
  final currentDate = DateTime.now().obs;
  final workHours = "08:00 - 17:00".obs;
  final checkInTime = Rxn<String>();
  final checkOutTime = Rxn<String>();
  final todayAttendance = Rxn<attendance.AttendanceModel>();

  @override
  void onInit() {
    super.onInit();
    currentDay.value = JamKerjaService.getCurrentDayName();
    
    // Load data in parallel for better performance
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      // Load critical data first
      await Future.wait([
        loadProfile(),
        loadJamKerja(),
      ]);
      
      // Load secondary data in background
      Future.wait([
        loadMonthlySummary(),
        loadTodayAttendance(),
      ]);
    } catch (e) {
      print('Error loading initial data: $e');
    }
  }

  void changePage(int index) {
    if (index == currentIndex.value) return;

    switch (index) {
      case 0: // Home
        currentIndex.value = index;
        break;
      case 1: // Attendance
        currentIndex.value = index;
        Get.toNamed(routes.Routes.ATTENDANCE);
        break;
      case 2: // Profile
        currentIndex.value = index;
        Get.toNamed(routes.Routes.PROFILE);
        break;
    }
  }

  Future<void> loadProfile() async {
    try {
      final profileService = Get.find<ProfileService>();
      final result = await profileService.getProfile();
      if (result != null) {
        profile.value = result;
      }
    } catch (e) {
      print('Error loading profile: $e');
    }
  }

  Future<void> loadJamKerja() async {
    try {
      isLoadingJamKerja.value = true;
      final schedules = await JamKerjaService.getJamKerja();
      jamKerjaList.assignAll(schedules);

      // Get today's schedule
      final today = await JamKerjaService.getTodaySchedule(schedules);
      todaySchedule.value = today;
    } catch (e) {
      print('Error loading jam kerja: $e');
    } finally {
      isLoadingJamKerja.value = false;
    }
  }

  Future<void> loadAttendanceRecap() async {
    try {
      // TODO: Implement API call to get attendance recap data
      // For now, initialize with zero values
      attendanceRecap.value = AttendanceRecapModel(
        attendDays: 0,
        permitDays: 0,
        leaveBalance: 0,
      );
    } catch (e) {
      print('Error loading attendance recap: $e');
    }
  }

  Future<void> loadMonthlySummary() async {
    try {
      isLoading.value = true;
      final response = await _apiService.get('/absensi/monthly-summary');
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final summaryResponse = AttendanceSummaryResponse.fromJson(responseData);
        monthlySummary.value = summaryResponse.data.summary;
      }
    } catch (e) {
      print('Error loading monthly summary: $e');
      monthlySummary.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  // Load today's attendance status
  Future<void> loadTodayAttendance() async {
    try {
      final attendanceService = Get.find<AttendanceService>();
      final attendance = await attendanceService.getTodayAttendance();
      if (attendance != null) {
        todayAttendance.value = attendance;
        
        // Format check-in and check-out times
        if (attendance.jamMasuk != null && attendance.jamMasuk!.isNotEmpty) {
          checkInTime.value = formatTimeToIndonesian(attendance.jamMasuk);
        }
        
        if (attendance.jamPulang != null && attendance.jamPulang!.isNotEmpty) {
          checkOutTime.value = formatTimeToIndonesian(attendance.jamPulang);
        }
      }
    } catch (e) {
      print('Error loading today attendance: $e');
    }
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
        DateTime dateTime = DateTime.parse(time);
        return DateFormat('HH:mm').format(dateTime);
      }

      // Handle time-only format
      return time.substring(0, 5); // Extract HH:mm
    } catch (e) {
      print('Error formatting time: $e');
      return time;
    }
  }

  String getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Selamat Pagi';
    } else if (hour < 15) {
      return 'Selamat Siang';
    } else if (hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  String getFormattedDate() {
    final days = [
      'Minggu',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu'
    ];
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];

    final date = currentDate.value;
    return '${days[date.weekday % 7]}\n${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
