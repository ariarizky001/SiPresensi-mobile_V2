class ProfileModel {
  final int id;
  final String name;
  final String email;
  final String username;
  final String? emailVerifiedAt;
  final String role;
  final String? createdAt;
  final String? updatedAt;
  final String? unitKerja;
  final String? jabatan;
  final PegawaiData? pegawaiData;

  ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    this.emailVerifiedAt,
    required this.role,
    this.createdAt,
    this.updatedAt,
    this.unitKerja,
    this.jabatan,
    this.pegawaiData,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final pegawaiData = json['pegawai_data'] != null 
        ? PegawaiData.fromJson(json['pegawai_data']) 
        : null;
    
    return ProfileModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      emailVerifiedAt: json['email_verified_at'],
      role: json['role'] ?? '',
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      unitKerja: pegawaiData?.unitKerja?.namaUnit ?? 'DINAS PENDIDIKAN DAN KEBUDAYAAN',
      jabatan: pegawaiData?.jabatan ?? 'PENGELOLA TENAGA KEPENDIDIKAN',
      pegawaiData: pegawaiData,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'username': username,
        'email_verified_at': emailVerifiedAt,
        'role': role,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'unit_kerja': unitKerja,
        'jabatan': jabatan,
        'pegawai_data': pegawaiData?.toJson(),
      };
}

class PegawaiData {
  final String? nik;
  final String? jabatan;
  final String? telepon;
  final String? foto;
  final UnitKerja? unitKerja;

  PegawaiData({
    this.nik,
    this.jabatan,
    this.telepon,
    this.foto,
    this.unitKerja,
  });

  factory PegawaiData.fromJson(Map<String, dynamic> json) => PegawaiData(
    nik: json['nik'],
    jabatan: json['jabatan'],
    telepon: json['telepon'],
    foto: json['foto'],
    unitKerja: json['unit_kerja'] != null 
        ? UnitKerja.fromJson(json['unit_kerja']) 
        : null,
  );

  Map<String, dynamic> toJson() => {
    'nik': nik,
    'jabatan': jabatan,
    'telepon': telepon,
    'foto': foto,
    'unit_kerja': unitKerja?.toJson(),
  };
}

class UnitKerja {
  final String? kodeUnit;
  final String? namaUnit;
  final String? status;

  UnitKerja({
    this.kodeUnit,
    this.namaUnit,
    this.status,
  });

  factory UnitKerja.fromJson(Map<String, dynamic> json) => UnitKerja(
    kodeUnit: json['kode_unit'],
    namaUnit: json['nama_unit'],
    status: json['status'],
  );

  Map<String, dynamic> toJson() => {
    'kode_unit': kodeUnit,
    'nama_unit': namaUnit,
    'status': status,
  };
}
