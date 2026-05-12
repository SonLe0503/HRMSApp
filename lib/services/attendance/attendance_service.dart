import '../api/api_client.dart';
import 'attendance_models.dart';

class AttendanceService {
  AttendanceService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<AttendanceDetail> fetchMyToday() async {
    final response = await _apiClient.get('/Attendance/my-today');

    if (response is Map<String, dynamic>) {
      return AttendanceDetail.fromJson(response);
    }

    return const AttendanceDetail();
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
