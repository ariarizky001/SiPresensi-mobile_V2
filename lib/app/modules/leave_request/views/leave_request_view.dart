import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/leave_request_controller.dart';

class LeaveRequestView extends GetView<LeaveRequestController> {
  const LeaveRequestView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permohonan Cuti'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Get.toNamed('/leave-request/history'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Leave type selection
            _buildLeaveTypeSection(),
            const SizedBox(height: 16),

            // Date selection
            _buildDateSection(),
            const SizedBox(height: 16),

            // Description
            _buildDescriptionSection(),
            const SizedBox(height: 16),

            // File attachment
            _buildFileSection(),
            const SizedBox(height: 24),

            // Submit button
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveTypeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jenis Pengajuan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Obx(() => DropdownButtonFormField<String>(
              value: controller.selectedLeaveType.value.isEmpty 
                  ? null 
                  : controller.selectedLeaveType.value,
              decoration: InputDecoration(
                hintText: 'Pilih jenis pengajuan',
                border: const OutlineInputBorder(),
                errorText: controller.formErrors['jenis_pengajuan'],
              ),
              items: controller.leaveTypes.map((String type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (String? value) {
                if (value != null) {
                  controller.setLeaveType(value);
                }
              },
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Periode Cuti',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Obx(() => TextFormField(
                    readOnly: true,
                    controller: TextEditingController(
                      text: controller.startDate.value.isEmpty 
                          ? '' 
                          : controller.formatDateForDisplay(controller.startDate.value),
                    ),
                    decoration: InputDecoration(
                      labelText: 'Tanggal Mulai',
                      border: const OutlineInputBorder(),
                      suffixIcon: controller.isValidatingOverlap.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.calendar_today),
                      errorText: controller.formErrors['tanggal_mulai'],
                    ),
                    onTap: controller.isValidatingOverlap.value 
                        ? null 
                        : () => _selectDate(Get.context!, true, controller),
                  )),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Obx(() => TextFormField(
                    readOnly: true,
                    controller: TextEditingController(
                      text: controller.endDate.value.isEmpty 
                          ? '' 
                          : controller.formatDateForDisplay(controller.endDate.value),
                    ),
                    decoration: InputDecoration(
                      labelText: 'Tanggal Selesai',
                      border: const OutlineInputBorder(),
                      suffixIcon: controller.isValidatingOverlap.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.calendar_today),
                      errorText: controller.formErrors['tanggal_selesai'],
                    ),
                    onTap: controller.isValidatingOverlap.value 
                        ? null 
                        : () => _selectDate(Get.context!, false, controller),
                  )),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (controller.startDate.value.isNotEmpty && 
                  controller.endDate.value.isNotEmpty) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'Total hari: ${controller.calculatedDays} hari',
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionSection() {
    return Card(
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
            const SizedBox(height: 12),
            Obx(() => TextFormField(
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Masukkan alasan atau keterangan cuti',
                border: const OutlineInputBorder(),
                errorText: controller.formErrors['keterangan'],
              ),
              onChanged: controller.setDescription,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildFileSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bukti Pendukung (Opsional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Format: PDF, JPG, JPEG, PNG (Maks. 2MB)',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (controller.selectedFile.value != null) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.attach_file, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          controller.selectedFile.value!.path.split('/').last,
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: controller.removeFile,
                      ),
                    ],
                  ),
                );
              } else {
                return OutlinedButton.icon(
                  onPressed: controller.pickFile,
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Pilih File'),
                );
              }
            }),
            if (controller.formErrors['bukti_file'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  controller.formErrors['bukti_file']!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() => ElevatedButton(
      onPressed: controller.isSubmitting.value ? null : controller.submitLeaveRequest,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      child: controller.isSubmitting.value
          ? const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                SizedBox(width: 12),
                Text('Mengirim...'),
              ],
            )
          : const Text(
              'Kirim Permohonan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
    ));
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate, LeaveRequestController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: isStartDate ? DateTime.now() : DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      if (isStartDate) {
        controller.setStartDate(picked);
      } else {
        controller.setEndDate(picked);
      }
    }
  }
}
