import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';
import '../../../services/attendance/attendance_models.dart';
import '../../../services/attendance/attendance_service.dart';

class MyAttendancePage extends StatefulWidget {
  const MyAttendancePage({super.key});

  @override
  State<MyAttendancePage> createState() => _MyAttendancePageState();
}

class _MyAttendancePageState extends State<MyAttendancePage> {
  final _attendanceService = AttendanceService();
  AttendanceDetail? _today;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  Future<void> _loadToday() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final today = await _attendanceService.fetchMyToday();
      if (!mounted) return;

      setState(() => _today = today);
    } catch (_) {
      if (!mounted) return;

      setState(() => _error = 'Không tải được dữ liệu chấm công hôm nay.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _submit(
    Future<void> Function() action,
    String successMessage,
  ) async {
    setState(() => _submitting = true);

    try {
      await action();
      await _loadToday();

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Thao tác thất bại.')));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendance = _today?.attendance;

    return MobilePageWrapper(
      title: 'Chấm công của tôi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'attendance', label: Text('Chấm công')),
              ButtonSegment(value: 'schedule', label: Text('Lịch làm việc')),
            ],
            selected: const {'attendance'},
            onSelectionChanged: (_) {},
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            MobileCard(
              child: Column(
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _loadToday,
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            )
          else
            MobileCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attendance?.attendanceDate ?? 'Hôm nay',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _TimeBox(
                          label: 'Giờ vào',
                          time: _formatTime(attendance?.checkInTime),
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TimeBox(
                          label: 'Giờ ra',
                          time: _formatTime(attendance?.checkOutTime),
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _submitting
                        ? null
                        : () => _submit(
                            _attendanceService.checkIn,
                            'Check-in thành công!',
                          ),
                    icon: const Icon(Icons.login),
                    label: const Text('Check-in'),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: _submitting
                        ? null
                        : () => _submit(
                            _attendanceService.checkOut,
                            'Check-out thành công!',
                          ),
                    icon: const Icon(Icons.logout),
                    label: const Text('Check-out'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          const MobileCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lịch gần nhất',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.event_available_outlined),
                  title: Text('Ca hành chính'),
                  subtitle: Text('08:30 - 17:30'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String? value) {
    if (value == null || value.isEmpty) {
      return '--:--';
    }

    final dateTime = DateTime.tryParse(value);
    if (dateTime == null) {
      return value;
    }

    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }
}

class _TimeBox extends StatelessWidget {
  const _TimeBox({
    required this.label,
    required this.time,
    required this.color,
  });

  final String label;
  final String time;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: color, fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              time,
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
