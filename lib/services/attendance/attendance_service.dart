import 'dart:developer' as dev;

import '../api/api_client.dart';
import 'attendance_models.dart';

class AttendanceService {
  AttendanceService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<AttendanceDetail> fetchMyToday() async {
    final response = await _apiClient.get('/Attendance/my-today');
    dev.log('[AttendanceSvc] my-today raw: $response', name: 'attendance');

    if (response is Map<String, dynamic>) {
      // Check if wrapped in data
      final data = response.containsKey('data') ? response['data'] : response;
      dev.log('[AttendanceSvc] my-today parsed data: $data', name: 'attendance');
      if (data is Map<String, dynamic>) {
        return AttendanceDetail.fromJson(data);
      }
    }

    dev.log('[AttendanceSvc] my-today: no valid response, returning empty', name: 'attendance');
    return const AttendanceDetail();
  }

  Future<List<AttendanceRecord>> fetchMyHistory({
    String? fromDate,
    String? toDate,
  }) async {
    final response = await _apiClient.get(
      '/Attendance/my-history',
      queryParameters: {
        if (fromDate != null) 'fromDate': fromDate,
        if (toDate != null) 'toDate': toDate,
      },
    );
    dev.log('[AttendanceSvc] my-history raw type=${response.runtimeType}: $response', name: 'attendance');

    List<dynamic>? list;
    if (response is Map<String, dynamic> && response['data'] is List) {
      list = response['data'] as List;
    } else if (response is List) {
      list = response;
    }

    dev.log('[AttendanceSvc] my-history list count: ${list?.length ?? "null"}', name: 'attendance');
    if (list == null) return [];

    return list
        .whereType<Map<String, dynamic>>()
        .map(AttendanceRecord.fromJson)
        .toList();
  }

  Future<List<ShiftAssignment>> fetchMySchedule({
    String? fromDate,
    String? toDate,
  }) async {
    final response = await _apiClient.get(
      '/ShiftAssignments/my-schedule',
      queryParameters: {
        if (fromDate != null) 'fromDate': fromDate,
        if (toDate != null) 'toDate': toDate,
      },
    );
    dev.log('[AttendanceSvc] my-schedule raw type=${response.runtimeType}: $response', name: 'attendance');

    // API trả về { data: [...] } hoặc trực tiếp [...]
    List<dynamic>? list;
    if (response is Map<String, dynamic> && response['data'] is List) {
      list = response['data'] as List;
    } else if (response is List) {
      list = response;
    }

    dev.log('[AttendanceSvc] my-schedule list count: ${list?.length ?? "null"}', name: 'attendance');
    if (list == null) return [];

    return list
        .whereType<Map<String, dynamic>>()
        .map(ShiftAssignment.fromJson)
        .toList();
  }

  Future<void> checkIn() {
    return _apiClient.post(
      '/Attendance/checkin',
      body: {
        'remarks': 'Check-in từ Flutter Mobile',
        'deviceInfo': 'peoplecore_mobile',
      },
    );
  }

  Future<void> checkOut() {
    return _apiClient.post(
      '/Attendance/checkout',
      body: {
        'remarks': 'Check-out từ Flutter Mobile',
        'deviceInfo': 'peoplecore_mobile',
      },
    );
  }
}
