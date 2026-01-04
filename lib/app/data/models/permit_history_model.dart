class PermitHistoryModel {
  final String date;
  final String type;
  final String reason;
  final String status;
  final String? startDate;
  final String? endDate;

  PermitHistoryModel({
    required this.date,
    required this.type,
    required this.reason,
    required this.status,
    this.startDate,
    this.endDate,
  });

  factory PermitHistoryModel.fromJson(Map<String, dynamic> json) {
    return PermitHistoryModel(
      date: json['date'],
      type: json['type'],
      reason: json['reason'],
      status: json['status'],
      startDate: json['start_date'],
      endDate: json['end_date'],
    );
  }
}
