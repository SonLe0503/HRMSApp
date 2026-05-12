class AttendanceDetail {
  const AttendanceDetail({this.attendance});

  final AttendanceRecord? attendance;

  factory AttendanceDetail.fromJson(Map<String, dynamic> json) {
    final attendanceJson = json['attendance'];

    return AttendanceDetail(
      attendance: attendanceJson is Map<String, dynamic>
          ? AttendanceRecord.fromJson(attendanceJson)
          : null,
    );
  }
}

class AttendanceRecord {
  const AttendanceRecord({
    this.attendanceId,
    this.employeeName,
    this.attendanceDate,
    this.shiftName,
    this.checkInTime,
    this.checkOutTime,
    this.status,
  });

  final int? attendanceId;
  final String? employeeName;
  final String? attendanceDate;
  final String? shiftName;
  final String? checkInTime;
  final String? checkOutTime;
  final String? status;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      attendanceId: int.tryParse(json['attendanceId']?.toString() ?? ''),
      employeeName: json['employeeName']?.toString(),
      attendanceDate: json['attendanceDate']?.toString(),
      shiftName: json['shiftName']?.toString(),
      checkInTime: json['checkInTime']?.toString(),
      checkOutTime: json['checkOutTime']?.toString(),
      status: json['status']?.toString(),
    );
  }
}
