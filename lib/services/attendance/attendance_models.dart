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
    this.workingHours,
    this.status,
  });

  final int? attendanceId;
  final String? employeeName;
  final String? attendanceDate;
  final String? shiftName;
  final String? checkInTime;
  final String? checkOutTime;
  final double? workingHours;
  final String? status;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      attendanceId: int.tryParse(json['attendanceId']?.toString() ?? ''),
      employeeName: json['employeeName']?.toString(),
      attendanceDate: json['attendanceDate']?.toString(),
      shiftName: json['shiftName']?.toString(),
      checkInTime: json['checkInTime']?.toString(),
      checkOutTime: json['checkOutTime']?.toString(),
      workingHours: double.tryParse(json['workingHours']?.toString() ?? ''),
      status: json['status']?.toString(),
    );
  }
}

class ShiftAssignment {
  const ShiftAssignment({
    required this.assignmentId,
    required this.assignmentDate,
    this.shiftCode,
    this.shiftName,
    this.startTime,
    this.endTime,
    this.status,
  });

  final int assignmentId;
  final String assignmentDate;
  final String? shiftCode;
  final String? shiftName;
  final String? startTime;
  final String? endTime;
  final String? status;

  factory ShiftAssignment.fromJson(Map<String, dynamic> json) {
    return ShiftAssignment(
      assignmentId: int.tryParse(json['assignmentId']?.toString() ?? '') ?? 0,
      assignmentDate: json['assignmentDate']?.toString() ?? '',
      shiftCode: json['shiftCode']?.toString(),
      shiftName: json['shiftName']?.toString(),
      startTime: json['startTime']?.toString(),
      endTime: json['endTime']?.toString(),
      status: json['status']?.toString(),
    );
  }
}
