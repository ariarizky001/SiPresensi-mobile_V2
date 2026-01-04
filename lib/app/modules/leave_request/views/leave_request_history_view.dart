import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/leave_request_history_controller.dart';

class LeaveRequestHistoryView extends GetView<LeaveRequestHistoryController> {
  const LeaveRequestHistoryView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Permohonan Cuti'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refreshLeaveRequestStatus,
            tooltip: 'Perbarui Status',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingRequests.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.leaveRequests.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'Belum ada permohonan cuti',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshLeaveRequestStatus,
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: controller.leaveRequests.length,
            itemBuilder: (context, index) {
              final request = controller.leaveRequests[index];
              return _buildRequestCard(request);
            },
          ),
        );
      }),
    );
  }

  Widget _buildRequestCard(request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    request.jenisPengajuan,
                    style: const TextStyle(
                      fontSize: 16,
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
            const SizedBox(height: 12),

            // Date range
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${controller.formatDateForDisplay(request.tanggalMulai)} - ${controller.formatDateForDisplay(request.tanggalSelesai)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Duration
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${request.jumlahHari} hari',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Description
            if (request.keterangan.isNotEmpty) ...[
              const Text(
                'Keterangan:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                request.keterangan,
                style: const TextStyle(
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
            ],

            // Rejection reason (if rejected)
            if (request.status == 'rejected' && request.alasanPenolakan != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.cancel, size: 16, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          'Alasan Penolakan:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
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
              const SizedBox(height: 8),
            ],

            // File attachment
            if (request.buktiFile != null) ...[
              Row(
                children: [
                  const Icon(Icons.attach_file, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'File terlampir',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openFile(request.buktiFile),
                    child: const Text('Lihat'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            // Submission date
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'Diajukan: ${controller.formatDateForDisplay(request.tanggalPengajuan)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),

            // Action buttons
            if (request.status == 'pending') ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _showCancelDialog(request.id),
                    child: const Text(
                      'Batalkan',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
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
        title: const Text('Batalkan Permohonan'),
        content: const Text(
          'Apakah Anda yakin ingin membatalkan permohonan cuti ini?',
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
