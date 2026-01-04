import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../controllers/attendance_history_controller.dart';
import '../../../data/models/attendance_history_model.dart';

class AttendanceHistoryView extends GetView<AttendanceHistoryController> {
  const AttendanceHistoryView({Key? key}) : super(key: key);

  String formatDateTime(String? dateTimeStr) {
    if (dateTimeStr == null) return '-';
    try {
      final dateTime = DateTime.parse(dateTimeStr).toLocal();
      return DateFormat('HH:mm').format(dateTime);
    } catch (e) {
      print('Error formatting date: $e');
      return dateTimeStr;
    }
  }

  String formatDate(String? dateTimeStr) {
    if (dateTimeStr == null) return '-';
    try {
      final dateTime = DateTime.parse(dateTimeStr).toLocal();
      // Initialize the local date formatting
      initializeDateFormatting('id_ID');
      // Format: Senin, 1 Januari 2024
      return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dateTime);
    } catch (e) {
      print('Error formatting date: $e');
      return dateTimeStr;
    }
  }

  String getMonthName(int month) {
    initializeDateFormatting('id_ID');
    final date = DateTime(2024, month);
    return DateFormat('MMMM', 'id_ID').format(date);
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'hadir':
        return Colors.green;
      case 'terlambat':
        return Colors.orange;
      case 'izin':
        return Colors.blue;
      case 'sakit':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget buildMonthYearSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(Get.context!).primaryColor.withOpacity(0.1),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              value: controller.selectedMonth.value,
              decoration: const InputDecoration(
                labelText: 'Bulan',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              items: List.generate(12, (index) => index + 1)
                  .map((month) => DropdownMenuItem(
                        value: month,
                        child: Text(getMonthName(month)),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) controller.updateMonth(value);
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: DropdownButtonFormField<int>(
              value: controller.selectedYear.value,
              decoration: const InputDecoration(
                labelText: 'Tahun',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              items: controller.years
                  .map((year) => DropdownMenuItem(
                        value: year,
                        child: Text(year.toString()),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) controller.updateYear(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAttendanceCard(AttendanceHistoryModel attendance) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(attendance.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    attendance.status.toUpperCase(),
                    style: TextStyle(
                      color: getStatusColor(attendance.status),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Indikator cuti/izin
                if (attendance.isLeave()) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.event_available,
                          size: 12,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          attendance.getLeaveTypeLabel(),
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    formatDate(attendance.tanggal),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.login, color: Colors.blue, size: 28),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jam Masuk',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatDateTime(attendance.jamMasuk),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.logout, color: Colors.red, size: 28),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jam Pulang',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        attendance.jamPulang != null
                            ? formatDateTime(attendance.jamPulang)
                            : 'Belum Absen Pulang',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: attendance.jamPulang != null
                              ? Colors.black
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Informasi cuti/izin jika ada
            if (attendance.isLeave()) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_available, color: Colors.orange, size: 28),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cuti/Izin: ${attendance.getLeaveTypeLabel()}',
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Status: ${attendance.getLeaveStatusLabel()}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget buildSummaryCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan Bulan Ini',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() {
              final summary = controller.monthlySummary.value;
              if (summary == null) {
                return const Center(
                  child: Text(
                    'Tidak ada data ringkasan',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryItem(
                          'Total Hari',
                          summary.totalDays.toString(),
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSummaryItem(
                          'Hadir',
                          summary.present.toString(),
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSummaryItem(
                          'Terlambat',
                          summary.late.toString(),
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryItem(
                          'Sakit',
                          summary.sick.toString(),
                          Colors.red,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSummaryItem(
                          'Izin',
                          summary.leave.toString(),
                          Colors.purple,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSummaryItem(
                          'Absen',
                          summary.absent.toString(),
                          Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Riwayat Absensi'),
          centerTitle: true,
          bottom: TabBar(
            onTap: controller.changeTab,
            tabs: const [
              Tab(text: 'Hari Ini'),
              Tab(text: 'Bulanan'),
            ],
          ),
        ),
        body: Obx(() {
          // Debug information
          print('isLoading: ${controller.isLoading.value}');
          print('todayAttendance: ${controller.todayAttendance.value}');

          if (controller.isLoading.value) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat data...'),
                ],
              ),
            );
          }

          return TabBarView(
            children: [
              // Today's Attendance Tab
              RefreshIndicator(
                onRefresh: () => controller.loadTodayAttendance(),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (controller.todayAttendance.value == null)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/default_avatar.png',
                              width: 150,
                              height: 150,
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Belum ada absensi hari ini',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      buildAttendanceCard(controller.todayAttendance.value!),
                  ],
                ),
              ),
              // Monthly Attendance Tab
              RefreshIndicator(
                onRefresh: () => controller.loadMonthlyAttendance(),
                child: Column(
                  children: [
                    buildMonthYearSelector(),
                    buildSummaryCard(),
                    Expanded(
                      child: controller.filteredMonthlyAttendance.isEmpty
                          ? const Center(
                              child: Text(
                                'Tidak ada data absensi untuk bulan ini',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: controller.filteredMonthlyAttendance.length,
                              itemBuilder: (context, index) {
                                final attendance = controller.filteredMonthlyAttendance[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: buildAttendanceCard(attendance),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
