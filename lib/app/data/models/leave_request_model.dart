class LeaveRequestModel {
  final int id;
  final String jenisPengajuan;
  final String tanggalPengajuan;
  final String tanggalMulai;
  final String tanggalSelesai;
  final int jumlahHari;
  final String keterangan;
  final String status;
  final String statusLabel;
  final String? alasanPenolakan;
  final String? buktiFile;
  final String createdAt;
  final String? updatedAt;
  final UserInfo? user;

  LeaveRequestModel({
    required this.id,
    required this.jenisPengajuan,
    required this.tanggalPengajuan,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.jumlahHari,
    required this.keterangan,
    required this.status,
    required this.statusLabel,
    this.alasanPenolakan,
    this.buktiFile,
    required this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    return LeaveRequestModel(
      id: json['id'] ?? 0,
      jenisPengajuan: json['jenis_pengajuan'] ?? '',
      tanggalPengajuan: json['tanggal_pengajuan'] ?? '',
      tanggalMulai: json['tanggal_mulai'] ?? '',
      tanggalSelesai: json['tanggal_selesai'] ?? '',
      jumlahHari: json['jumlah_hari'] ?? 0,
      keterangan: json['keterangan'] ?? '',
      status: json['status'] ?? '',
      statusLabel: json['status_label'] ?? '',
      alasanPenolakan: json['alasan_penolakan'],
      buktiFile: json['bukti_file'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'],
      user: json['user'] != null ? UserInfo.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jenis_pengajuan': jenisPengajuan,
      'tanggal_pengajuan': tanggalPengajuan,
      'tanggal_mulai': tanggalMulai,
      'tanggal_selesai': tanggalSelesai,
      'jumlah_hari': jumlahHari,
      'keterangan': keterangan,
      'status': status,
      'status_label': statusLabel,
      'alasan_penolakan': alasanPenolakan,
      'bukti_file': buktiFile,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'user': user?.toJson(),
    };
  }

  // Helper method to get status color
  String getStatusColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'orange';
      case 'approved':
        return 'green';
      case 'rejected':
        return 'red';
      default:
        return 'grey';
    }
  }

  // Helper method to get status icon
  String getStatusIcon() {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'hourglass_empty';
      case 'approved':
        return 'check_circle';
      case 'rejected':
        return 'cancel';
      default:
        return 'help';
    }
  }
}

class LeaveRequestResponse {
  final bool success;
  final String message;
  final LeaveRequestModel? data;

  LeaveRequestResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory LeaveRequestResponse.fromJson(Map<String, dynamic> json) {
    LeaveRequestModel? dataModel;
    
    if (json['data'] != null) {
      if (json['data'] is Map) {
        final dataMap = json['data'] as Map<String, dynamic>;
        
        // Check for nested arrays in common keys
        if (dataMap['cuti'] is List && (dataMap['cuti'] as List).isNotEmpty) {
          // Handle array response - take first item
          dataModel = LeaveRequestModel.fromJson((dataMap['cuti'] as List).first);
        } else if (dataMap['history'] is List && (dataMap['history'] as List).isNotEmpty) {
          // Handle array response - take first item
          dataModel = LeaveRequestModel.fromJson((dataMap['history'] as List).first);
        } else if (dataMap['data'] is List && (dataMap['data'] as List).isNotEmpty) {
          // Handle array response - take first item
          dataModel = LeaveRequestModel.fromJson((dataMap['data'] as List).first);
        } else {
          // Handle single object response
          dataModel = LeaveRequestModel.fromJson(dataMap);
        }
      } else if (json['data'] is List && (json['data'] as List).isNotEmpty) {
        // Handle direct array response - take first item
        dataModel = LeaveRequestModel.fromJson((json['data'] as List).first);
      }
    }
    
    return LeaveRequestResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: dataModel,
    );
  }
}

class LeaveRequestListResponse {
  final bool success;
  final String message;
  final List<LeaveRequestModel> data;

  LeaveRequestListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LeaveRequestListResponse.fromJson(Map<String, dynamic> json) {
    List<LeaveRequestModel> dataList = [];
    
    print('LeaveRequestListResponse parsing: ${json['data']}'); // Debug log
    print('Data type: ${json['data'].runtimeType}'); // Debug log
    
    try {
      if (json['data'] != null) {
        if (json['data'] is List) {
          // Handle direct array response
          dataList = (json['data'] as List<dynamic>)
              .map((item) => LeaveRequestModel.fromJson(item))
              .toList();
          print('Parsed direct array: ${dataList.length} items'); // Debug log
        } else if (json['data'] is Map) {
          final dataMap = json['data'] as Map<String, dynamic>;
          print('DataMap keys: ${dataMap.keys.toList()}'); // Debug log
          
          // Check for nested arrays in common keys
          if (dataMap['history'] is List) {
            dataList = (dataMap['history'] as List<dynamic>)
                .map((item) => LeaveRequestModel.fromJson(item))
                .toList();
            print('Parsed history array: ${dataList.length} items'); // Debug log
          } else if (dataMap['cuti'] is List) {
            dataList = (dataMap['cuti'] as List<dynamic>)
                .map((item) => LeaveRequestModel.fromJson(item))
                .toList();
            print('Parsed cuti array: ${dataList.length} items'); // Debug log
          } else if (dataMap['data'] is List) {
            dataList = (dataMap['data'] as List<dynamic>)
                .map((item) => LeaveRequestModel.fromJson(item))
                .toList();
            print('Parsed nested data array: ${dataList.length} items'); // Debug log
          } else {
            // Handle single object response (wrap in list)
            dataList = [LeaveRequestModel.fromJson(dataMap)];
            print('Parsed single object: ${dataList.length} items'); // Debug log
          }
        } else {
          print('Unexpected data type: ${json['data'].runtimeType}'); // Debug log
          // Return empty list for unexpected types
          dataList = [];
        }
      } else {
        print('Data is null'); // Debug log
        dataList = [];
      }
    } catch (e) {
      print('Error parsing LeaveRequestListResponse: $e'); // Debug log
      print('Error stack trace: ${StackTrace.current}'); // Debug log
      dataList = []; // Return empty list on error
    }
    
    return LeaveRequestListResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: dataList,
    );
  }
}

class UserInfo {
  final int id;
  final String name;
  final String email;

  UserInfo({
    required this.id,
    required this.name,
    required this.email,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}
