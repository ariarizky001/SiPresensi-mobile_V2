class AttendanceModel {
  final int id;
  final int userId;
  final String tanggal;
  final String? jamMasuk;
  final String? jamPulang;
  final String status;
  final String? keterangan;
  final String? fotoMasuk;
  final String? fotoPulang;
  final String? lokasiMasuk;
  final String? lokasiPulang;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Tambahan untuk validasi keterlambatan
  final ValidationModel? validation;
  
  // Tambahan untuk cuti/izin
  final int? leaveRequestId;
  final String? leaveType;
  final String? leaveStatus;

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.tanggal,
    this.jamMasuk,
    this.jamPulang,
    required this.status,
    this.keterangan,
    this.fotoMasuk,
    this.fotoPulang,
    this.lokasiMasuk,
    this.lokasiPulang,
    this.createdAt,
    this.updatedAt,
    this.validation,
    this.leaveRequestId,
    this.leaveType,
    this.leaveStatus,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      tanggal: json['tanggal']?.toString() ?? '',
      jamMasuk: json['jam_masuk']?.toString(),
      jamPulang: json['jam_pulang']?.toString(),
      status: json['status']?.toString() ?? 'hadir',
      keterangan: json['keterangan'],
      fotoMasuk: json['foto_masuk'],
      fotoPulang: json['foto_pulang'],
      lokasiMasuk: json['lokasi_masuk'],
      lokasiPulang: json['lokasi_pulang'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      validation: json['validation'] != null ? ValidationModel.fromJson(json['validation']) : null,
      leaveRequestId: json['leave_request_id'],
      leaveType: json['leave_type'],
      leaveStatus: json['leave_status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'tanggal': tanggal,
      'jam_masuk': jamMasuk,
      'jam_pulang': jamPulang,
      'status': status,
      'keterangan': keterangan,
      'foto_masuk': fotoMasuk,
      'foto_pulang': fotoPulang,
      'lokasi_masuk': lokasiMasuk,
      'lokasi_pulang': lokasiPulang,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'validation': validation?.toJson(),
      'leave_request_id': leaveRequestId,
      'leave_type': leaveType,
      'leave_status': leaveStatus,
    };
  }

  bool isTerlambat() {
    return status.toLowerCase() == 'terlambat';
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

class ValidationModel {
  final String status;
  final double selisih;
  final String keterangan;
  final JamKerjaModel? jamKerja;

  ValidationModel({
    required this.status,
    required this.selisih,
    required this.keterangan,
    this.jamKerja,
  });

  factory ValidationModel.fromJson(Map<String, dynamic> json) {
    return ValidationModel(
      status: json['status'] ?? '',
      selisih: double.parse(json['selisih']?.toString() ?? '0'),
      keterangan: json['keterangan'] ?? '',
      jamKerja: json['jam_kerja'] != null ? JamKerjaModel.fromJson(json['jam_kerja']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'selisih': selisih,
      'keterangan': keterangan,
      'jam_kerja': jamKerja?.toJson(),
    };
  }
}

class JamKerjaModel {
  final String masuk;
  final int toleransi;
  final String batasMasuk;

  JamKerjaModel({
    required this.masuk,
    required this.toleransi,
    required this.batasMasuk,
  });

  factory JamKerjaModel.fromJson(Map<String, dynamic> json) {
    return JamKerjaModel(
      masuk: json['masuk'],
      toleransi: int.parse(json['toleransi'].toString()),
      batasMasuk: json['batas_masuk'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'masuk': masuk,
      'toleransi': toleransi,
      'batas_masuk': batasMasuk,
    };
  }
}
