class AttendanceHistoryResponse {
  final String message;
  final List<AttendanceHistoryModel> data;

  AttendanceHistoryResponse({
    required this.message,
    required this.data,
  });

  factory AttendanceHistoryResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceHistoryResponse(
      message: json['message'] ?? '',
      data: (json['data'] as List)
          .map((item) => AttendanceHistoryModel.fromJson(item))
          .toList(),
    );
  }
}

class AttendanceHistoryModel {
  final int id;
  final int userId;
  final String tanggal;
  final String? jamMasuk;
  final String? jamPulang;
  final String status;
  final String? lokasiMasuk;
  final String? fotoMasuk;
  final String? lokasiPulang;
  final String? fotoPulang;
  final String? keterangan;
  final String createdAt;
  final String updatedAt;
  
  // Tambahan untuk cuti/izin
  final int? leaveRequestId;
  final String? leaveType;
  final String? leaveStatus;

  AttendanceHistoryModel({
    required this.id,
    required this.userId,
    required this.tanggal,
    this.jamMasuk,
    this.jamPulang,
    required this.status,
    this.lokasiMasuk,
    this.fotoMasuk,
    this.lokasiPulang,
    this.fotoPulang,
    this.keterangan,
    required this.createdAt,
    required this.updatedAt,
    this.leaveRequestId,
    this.leaveType,
    this.leaveStatus,
  });

  factory AttendanceHistoryModel.fromJson(Map<String, dynamic> json) {
    return AttendanceHistoryModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      tanggal: json['tanggal'] ?? '',
      jamMasuk: json['jam_masuk'],
      jamPulang: json['jam_pulang'],
      status: json['status'] ?? '',
      lokasiMasuk: json['lokasi_masuk'],
      fotoMasuk: json['foto_masuk'],
      lokasiPulang: json['lokasi_pulang'],
      fotoPulang: json['foto_pulang'],
      keterangan: json['keterangan'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      leaveRequestId: json['leave_request_id'],
      leaveType: json['leave_type'],
      leaveStatus: json['leave_status'],
    );
  }

  // Helper methods untuk cuti/izin
  bool isLeave() {
    return leaveRequestId != null && leaveType != null;
  }

  bool isApprovedLeave() {
    return isLeave() && leaveStatus?.toLowerCase() == 'approved';
  }

  bool isPendingLeave() {
    return isLeave() && leaveStatus?.toLowerCase() == 'pending';
  }

  bool isRejectedLeave() {
    return isLeave() && leaveStatus?.toLowerCase() == 'rejected';
  }

  String getLeaveStatusLabel() {
    if (!isLeave()) return '';
    
    switch (leaveStatus?.toLowerCase()) {
      case 'approved':
        return 'Disetujui';
      case 'pending':
        return 'Menunggu Persetujuan';
      case 'rejected':
        return 'Ditolak';
      default:
        return leaveStatus ?? '';
    }
  }

  String getLeaveTypeLabel() {
    if (!isLeave()) return '';
    return leaveType ?? '';
  }
}
