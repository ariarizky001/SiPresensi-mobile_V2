class AttendanceSummaryResponse {
  final String message;
  final AttendanceSummaryData data;

  AttendanceSummaryResponse({
    required this.message,
    required this.data,
  });

  factory AttendanceSummaryResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceSummaryResponse(
      message: json['message'] ?? '',
      data: AttendanceSummaryData.fromJson(json['data'] ?? {}),
    );
  }
}

class AttendanceSummaryData {
  final AttendanceSummary summary;

  AttendanceSummaryData({
    required this.summary,
  });

  factory AttendanceSummaryData.fromJson(Map<String, dynamic> json) {
    return AttendanceSummaryData(
      summary: AttendanceSummary.fromJson(json['summary'] ?? {}),
    );
  }
}

class AttendanceSummary {
  final int totalDays;
  final int present;
  final int late;
  final int sick;
  final int leave;
  final int absent;
  final int month;
  final int year;
  final double totalLateMinutes;

  AttendanceSummary({
    required this.totalDays,
    required this.present,
    required this.late,
    required this.sick,
    required this.leave,
    required this.absent,
    required this.month,
    required this.year,
    required this.totalLateMinutes,
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      totalDays: _parseIntSafely(json['total_days']),
      present: _parseIntSafely(json['present']),
      late: _parseIntSafely(json['late']),
      sick: _parseIntSafely(json['sick']),
      leave: _parseIntSafely(json['leave']),
      absent: _parseIntSafely(json['absent']),
      month: _parseIntSafely(json['month']),
      year: _parseIntSafely(json['year']),
      totalLateMinutes: _parseDoubleSafely(json['total_late_minutes']),
    );
  }

  static int _parseIntSafely(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      try {
        return int.parse(value);
      } catch (e) {
        print('Error parsing int: $e for value: $value');
        return 0;
      }
    }
    return 0;
  }

  static double _parseDoubleSafely(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        print('Error parsing double: $e for value: $value');
        return 0.0;
      }
    }
    return 0.0;
  }
} 