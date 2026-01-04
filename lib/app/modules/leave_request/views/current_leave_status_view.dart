import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/leave_request_controller.dart';

class CurrentLeaveStatusView extends GetView<LeaveRequestController> {
  const CurrentLeaveStatusView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Status Ajuan Terkini'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadCurrentLeaveRequest,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingCurrent.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.currentLeaveRequest.value == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: Colors.green,
                ),
                SizedBox(height: 16),
                Text(
                  'Tidak ada ajuan cuti aktif',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Anda dapat mengajukan cuti baru',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }

        final request = controller.currentLeaveRequest.value!;
        return RefreshIndicator(
          onRefresh: controller.loadCurrentLeaveRequest,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                request.jenisPengajuan,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: controller.getStatusColor(request.status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: controller.getStatusColor(request.status).withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    controller.getStatusIcon(request.status),
                                    size: 16,
                                    color: controller.getStatusColor(request.status),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    request.statusLabel,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: controller.getStatusColor(request.status),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Date range
                        _buildInfoRow(
                          icon: Icons.calendar_today,
                          label: 'Periode Cuti',
                          value: '${controller.formatDateForDisplay(request.tanggalMulai)} - ${controller.formatDateForDisplay(request.tanggalSelesai)}',
                        ),
                        const SizedBox(height: 8),

                        // Duration
                        _buildInfoRow(
                          icon: Icons.access_time,
                          label: 'Durasi',
                          value: '${request.jumlahHari} hari',
                        ),
                        const SizedBox(height: 8),

                        // Submission date
                        _buildInfoRow(
                          icon: Icons.schedule,
                          label: 'Tanggal Pengajuan',
                          value: controller.formatDateForDisplay(request.tanggalPengajuan),
                        ),
                        const SizedBox(height: 8),

                        // User info (if available)
                        if (request.user != null) ...[
                          _buildInfoRow(
                            icon: Icons.person,
                            label: 'Pemohon',
                            value: request.user!.name,
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Description
                if (request.keterangan.isNotEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Keterangan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            request.keterangan,
                            style: const TextStyle(
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Rejection reason (if rejected)
                if (request.status == 'rejected' && request.alasanPenolakan != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.cancel, size: 20, color: Colors.red),
                              SizedBox(width: 8),
                              Text(
                                'Alasan Penolakan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            request.alasanPenolakan!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // File attachment
                if (request.buktiFile != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.attach_file, size: 20, color: Colors.blue),
                              SizedBox(width: 8),
                              Text(
                                'File Bukti',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  request.buktiFile!.split('/').last,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => _openFile(request.buktiFile),
                                child: const Text('Lihat File'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Action buttons
                if (request.status == 'pending') ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Aksi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => _showCancelDialog(request.id),
                              icon: const Icon(Icons.cancel),
                              label: const Text('Batalkan Ajuan'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  void _openFile(String? fileUrl) {
    if (fileUrl != null) {
      // You can implement file opening logic here
      // For now, just show a snackbar
      Get.snackbar(
        'Info',
        'Membuka file: ${fileUrl.split('/').last}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _showCancelDialog(int requestId) {
    Get.dialog(
      AlertDialog(
        title: const Text('Batalkan Ajuan'),
        content: const Text(
          'Apakah Anda yakin ingin membatalkan ajuan cuti ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.cancelLeaveRequest(requestId);
            },
            child: const Text(
              'Ya, Batalkan',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
