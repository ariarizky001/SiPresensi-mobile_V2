class JamKerjaModel {
  final int id;
  final String hari;
  final String jamMasuk;
  final String jamPulang;
  final String status;
  final String? keterangan;
  final String createdAt;
  final String updatedAt;

  JamKerjaModel({
    required this.id,
    required this.hari,
    required this.jamMasuk,
    required this.jamPulang,
    required this.status,
    this.keterangan,
    required this.createdAt,
    required this.updatedAt,
  });

  factory JamKerjaModel.fromJson(Map<String, dynamic> json) => JamKerjaModel(
        id: json['id'],
        hari: json['hari'],
        jamMasuk: json['jam_masuk'],
        jamPulang: json['jam_pulang'],
        status: json['status'],
        keterangan: json['keterangan'],
        createdAt: json['created_at'],
        updatedAt: json['updated_at'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'hari': hari,
        'jam_masuk': jamMasuk,
        'jam_pulang': jamPulang,
        'status': status,
        'keterangan': keterangan,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}
