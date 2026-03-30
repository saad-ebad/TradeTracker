enum AttendanceStatus { present, absent, halfDay }

class AttendanceRecord {
  final String employeeId;
  final DateTime date;
  AttendanceStatus status;
  final String? note;

  AttendanceRecord({
    required this.employeeId,
    required this.date,
    required this.status,
    this.note,
  });
}