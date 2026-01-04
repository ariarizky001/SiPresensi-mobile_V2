class OfficeLocationModel {
  final int id;
  final String kota;
  final String alamat;
  final double latitude;
  final double longitude;
  final bool digunakan;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  OfficeLocationModel({
    required this.id,
    required this.kota,
    required this.alamat,
    required this.latitude,
    required this.longitude,
    required this.digunakan,
    this.createdAt,
    this.updatedAt,
  });

  factory OfficeLocationModel.fromJson(Map<String, dynamic> json) {
    return OfficeLocationModel(
      id: json['id'],
      kota: json['kota'],
      alamat: json['alamat'],
      latitude: double.parse(json['latitude'].toString()),
      longitude: double.parse(json['longitude'].toString()),
      digunakan: json['digunakan'] == 1,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kota': kota,
      'alamat': alamat,
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'digunakan': digunakan ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
