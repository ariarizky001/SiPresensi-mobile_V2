class AttendanceRecapModel {
  final int attendDays;
  final int permitDays;
  final int leaveBalance;

  AttendanceRecapModel({
    required this.attendDays,
    required this.permitDays,
    required this.leaveBalance,
  });

  factory AttendanceRecapModel.fromJson(Map<String, dynamic> json) {
    return AttendanceRecapModel(
      attendDays: json['attend_days'] ?? 0,
      permitDays: json['permit_days'] ?? 0,
      leaveBalance: json['leave_balance'] ?? 0,
    );
  }
}
