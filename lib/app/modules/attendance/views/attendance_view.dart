// import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/attendance_controller.dart';
import '../../../routes/app_routes.dart';

class AttendanceView extends GetView<AttendanceController> {
  const AttendanceView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Check for active leave request and refresh attendance data when view is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.refreshLeaveRequestCheck();
      controller.refreshAttendanceData();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Absensi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offAllNamed(Routes.HOME),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Obx(() {
            final hasCheckedIn =
                controller.todayAttendance.value?.jamMasuk != null;
            final hasCheckedOut =
                controller.todayAttendance.value?.jamPulang != null;

            Color bgColor;
            String statusText;
            IconData statusIcon;

                        if (hasCheckedIn && hasCheckedOut) {
              bgColor = Colors.green;
              statusText = "Absensi Hari Ini Selesai";
              statusIcon = Icons.check_circle;
            } else if (hasCheckedIn) {
              bgColor = Colors.orange;
              statusText = "Sudah Absen Masuk";
              statusIcon = Icons.login;
            } else {
              bgColor = Colors.blue;
              statusText = "Belum Absen";
              statusIcon = Icons.access_time;
            }

                          return Container(
              color: bgColor,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                  Icon(statusIcon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    statusText,
                    style: const TextStyle(
                      color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                        );
                      }),
        ),
      ),
      body: Stack(
        children: [
          // Main content
          SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  // Location status and warning - Moved to top
                      Obx(() {
                        if (controller.isLoadingLocation.value) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                'Memuat lokasi...',
                                style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                        ),
                          );
                        }

                        if (controller.locationError.value.isNotEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline,
                                  color: Colors.red, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  controller.locationError.value,
                                  style: const TextStyle(color: Colors.red),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                            children: [
                              Icon(
                                controller.isWithinRadius.value 
                                    ? Icons.check_circle 
                                    : Icons.cancel,
                                color: controller.isWithinRadius.value 
                                    ? Colors.green 
                                    : Colors.red,
                                  size: 24,
                              ),
                              const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                controller.isWithinRadius.value
                                    ? 'Berada dalam radius'
                                    : 'Di luar radius kantor',
                                style: TextStyle(
                                  color: controller.isWithinRadius.value 
                                      ? Colors.green 
                                      : Colors.red,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: controller.refreshLocation,
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Perbarui'),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            ],
                            ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.orange.withOpacity(0.5),
                          ),
                        ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                                  Icon(Icons.info_outline,
                                      color: Colors.orange, size: 16),
                                  const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pastikan Anda berada dalam radius kantor untuk melakukan absensi',
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 12,
                                ),
                                      softWrap: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),

                  // Flutter Map Location Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lokasi Anda',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Flutter Map widget
                          Container(
                            height: 300, // Made taller for better visibility
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Obx(() {
                                if (controller.isLoadingLocation.value) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                if (controller.currentPosition.value == null) {
                                  return const Center(
                                    child: Text('Lokasi tidak tersedia'),
                                  );
                                }

                                final currentPosition =
                                    controller.currentPosition.value!;
                                final currentLatLng = LatLng(
                                  currentPosition.latitude,
                                  currentPosition.longitude,
                                );

                                List<Marker> markers = [
                                  // Current location marker
                                  Marker(
                                    point: currentLatLng,
                                    width: 80,
                                    height: 80,
                                    child: Column(
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blue,
                                            shape: BoxShape.circle,
                                          ),
                                          width: 16,
                                          height: 16,
                                        ),
                                        const Text(
                                          'Anda',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                                  ),
                                ];

                                // Office location marker and circle
                                List<CircleMarker> circles = [];

                                // Office location is now handled by backend validation
                                // Show a general office area circle around current location
                                circles.add(
                                  CircleMarker(
                                    point: currentLatLng,
                                    radius: 100, // 100 meters radius
                                    color: Colors.blue.withOpacity(0.2),
                                    borderColor: Colors.blue,
                                    borderStrokeWidth: 1,
                                  ),
                                );

                                return FlutterMap(
                                  options: MapOptions(
                                    initialCenter: currentLatLng,
                                    initialZoom: 15,
                                  ),
      children: [
                                    // Base map layer
                                    TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName:
                                          'com.aria.absensipegawaiv2',
                                    ),
                                    // Circle layer
                                    CircleLayer(circles: circles),
                                    // Marker layer
                                    MarkerLayer(markers: markers),
                                  ],
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Add padding at the bottom to make room for the fixed button
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // Fixed attendance button at the bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Obx(() {
                final hasCheckedIn =
                    controller.todayAttendance.value?.jamMasuk != null;
                final hasCheckedOut =
                    controller.todayAttendance.value?.jamPulang != null;

                if (hasCheckedIn && hasCheckedOut) {
                  // Tampilkan card selamat istirahat
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.green.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Selamat Istirahat',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
        Text(
                                'Absensi hari ini telah selesai',
          style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
          ),
        ),
      ],
                    ),
                  );
                }

                // Check if attendance is blocked due to leave request
                if (controller.isAttendanceBlocked.value) {
                  final activeRequest = controller.getActiveLeaveRequest();
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.red.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.block,
                              color: Colors.red,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Absensi Diblokir',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  ),
                                  Text(
                                    controller.getBlockReason(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: controller.refreshLeaveRequestCheck,
                              icon: const Icon(Icons.refresh, size: 16),
                              tooltip: 'Perbarui Status',
                            ),
                          ],
                        ),
                        if (activeRequest != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: Colors.blue.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline,
                                  color: Colors.blue,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Tanggal: ${activeRequest.tanggalMulai}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.blue,
                                        ),
                                      ),
                                      Text(
                                        'Jenis: ${activeRequest.jenisPengajuan}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.blue,
                                        ),
                                      ),
                                      Text(
                                        'Status: ${activeRequest.statusLabel}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.blue,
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
                  );
                }

                // Single attendance button that changes based on state
                return SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    onPressed: hasCheckedIn
                        ? (controller.canCheckOut() && controller.canPerformAttendance()
                            ? () => Get.toNamed('/attendance/check-out')
                            : null)
                        : (controller.canCheckIn() && controller.canPerformAttendance()
                            ? () => Get.toNamed('/attendance/check-in')
                            : null),
      style: ElevatedButton.styleFrom(
                      backgroundColor:
                          hasCheckedIn ? Colors.orange : Colors.green,
                      padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
                      disabledBackgroundColor: Colors.grey[300],
      ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
                          hasCheckedIn ? Icons.logout : Icons.login,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
          Text(
                          hasCheckedIn ? 'Absen Pulang' : 'Absen Masuk',
                          style: const TextStyle(
                            color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
