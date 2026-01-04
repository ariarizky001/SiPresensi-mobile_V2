import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/permit_history_controller.dart';

class PermitHistoryView extends GetView<PermitHistoryController> {
  const PermitHistoryView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Izin'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.permitList.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada riwayat izin',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadPermitHistory(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.permitList.length,
            itemBuilder: (context, index) {
              final permit = controller.permitList[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        permit.type,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          permit.status,
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'Tanggal: ${permit.date}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      if (permit.startDate != null &&
                          permit.endDate != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Periode: ${permit.startDate} - ${permit.endDate}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        'Alasan: ${permit.reason}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
