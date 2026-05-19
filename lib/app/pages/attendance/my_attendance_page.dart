import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';
import '../../../services/attendance/attendance_models.dart';
import '../../../services/attendance/attendance_service.dart';

// ── Status config ──────────────────────────────────────────────────────────────
const _statusMap = {
  'Present':        (label: 'Đi làm',           color: Colors.green),
  'Late':           (label: 'Đi trễ',           color: Colors.orange),
  'Absent':         (label: 'Vắng mặt',         color: Colors.red),
  'Incomplete':     (label: 'Thiếu giờ',        color: Colors.blue),
  'PaidLeave':      (label: 'Nghỉ phép',        color: Colors.cyan),
  'UnpaidLeave':    (label: 'Nghỉ không lương', color: Colors.purple),
  'LateEarlyLeave': (label: 'Về sớm',           color: Colors.deepOrange),
};

({String label, Color color}) _statusInfo(String? status) {
  if (status == null) return (label: 'Chưa chấm', color: Colors.grey);
  final s = _statusMap[status];
  return s ?? (label: status, color: Colors.grey);
}

// ── Helpers ────────────────────────────────────────────────────────────────────
String _fmtTime(String? value) {
  if (value == null || value.isEmpty) return '--:--';
  final dt = DateTime.tryParse(value);
  if (dt == null) return value;
  final l = dt.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

String _fmtDate(String? value) {
  if (value == null || value.isEmpty) return '--';
  final dt = DateTime.tryParse(value);
  if (dt == null) return value;
  final l = dt.toLocal();
  const weekdays = ['', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  return '${weekdays[l.weekday]}, ${l.day.toString().padLeft(2, '0')}/${l.month.toString().padLeft(2, '0')}/${l.year}';
}

String _fmtShortDate(String? value) {
  if (value == null || value.isEmpty) return '--';
  final dt = DateTime.tryParse(value);
  if (dt == null) return value;
  final l = dt.toLocal();
  return '${l.day.toString().padLeft(2, '0')}/${l.month.toString().padLeft(2, '0')}/${l.year}';
}

String _fmtDayLabel(String? value) {
  if (value == null || value.isEmpty) return '--';
  final dt = DateTime.tryParse(value);
  if (dt == null) return value;
  const weekdays = ['', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  return weekdays[dt.toLocal().weekday];
}

// ── Page ───────────────────────────────────────────────────────────────────────
class MyAttendancePage extends StatefulWidget {
  const MyAttendancePage({super.key});

  @override
  State<MyAttendancePage> createState() => _MyAttendancePageState();
}

class _MyAttendancePageState extends State<MyAttendancePage> {
  final _service = AttendanceService();

  // Attendance tab
  AttendanceDetail? _today;
  List<AttendanceRecord> _history = [];
  bool _loadingToday = true;
  bool _loadingHistory = false;
  bool _submitting = false;
  String? _errorToday;

  // Schedule tab
  List<ShiftAssignment> _schedule = [];
  bool _loadingSchedule = false;
  String _scheduleLabel = 'Tuần này';

  String _selectedView = 'attendance';

  @override
  void initState() {
    super.initState();
    _loadToday();
    _loadHistory();
    _loadSchedule(
      fromDate: _startOfWeek(),
      toDate: _endOfMonth(),
    );
  }

  // ── Date helpers ──────────────────────────────────────────────────────────
  static String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _startOfWeek() {
    final now = DateTime.now();
    return _iso(now.subtract(Duration(days: now.weekday - 1)));
  }

  static String _endOfWeek() {
    final now = DateTime.now();
    return _iso(now.add(Duration(days: 7 - now.weekday)));
  }

  static String _startOfNextWeek() {
    final now = DateTime.now();
    final monday = now.add(Duration(days: 8 - now.weekday));
    return _iso(monday);
  }

  static String _endOfNextWeek() {
    final now = DateTime.now();
    final sunday = now.add(Duration(days: 14 - now.weekday));
    return _iso(sunday);
  }

  static String _startOfMonth() {
    final now = DateTime.now();
    return _iso(DateTime(now.year, now.month, 1));
  }

  static String _endOfMonth() {
    final now = DateTime.now();
    return _iso(DateTime(now.year, now.month + 1, 0));
  }

  static String _startOfNextMonth() {
    final now = DateTime.now();
    return _iso(DateTime(now.year, now.month + 1, 1));
  }

  static String _endOfNextMonth() {
    final now = DateTime.now();
    return _iso(DateTime(now.year, now.month + 2, 0));
  }

  // ── Loaders ───────────────────────────────────────────────────────────────
  Future<void> _loadToday() async {
    setState(() { _loadingToday = true; _errorToday = null; });
    try {
      final today = await _service.fetchMyToday();
      if (!mounted) return;
      setState(() => _today = today);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorToday = 'Không tải được dữ liệu chấm công hôm nay.');
    } finally {
      if (mounted) setState(() => _loadingToday = false);
    }
  }

  Future<void> _loadHistory() async {
    setState(() => _loadingHistory = true);
    try {
      final now = DateTime.now();
      final from = _iso(DateTime(now.year, now.month, 1));
      final to = _iso(DateTime(now.year, now.month + 1, 0));
      final records = await _service.fetchMyHistory(fromDate: from, toDate: to);
      if (!mounted) return;
      setState(() => _history = records);
    } catch (_) {
      // ignore – history is secondary
    } finally {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  Future<void> _loadSchedule({required String fromDate, required String toDate}) async {
    setState(() => _loadingSchedule = true);
    try {
      final items = await _service.fetchMySchedule(fromDate: fromDate, toDate: toDate);
      if (!mounted) return;
      setState(() => _schedule = items);
    } catch (_) {
      // ignore
    } finally {
      if (mounted) setState(() => _loadingSchedule = false);
    }
  }

  // ── Submit ────────────────────────────────────────────────────────────────
  Future<void> _submit(Future<void> Function() action, String msg) async {
    setState(() => _submitting = true);
    try {
      await action();
      await _loadToday();
      await _loadHistory();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thao tác thất bại.')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  // ── Schedule period picker ────────────────────────────────────────────────
  void _showSchedulePicker() {
    final presets = [
      (label: 'Tuần này',  from: _startOfWeek(),      to: _endOfWeek()),
      (label: 'Tuần tới',  from: _startOfNextWeek(),  to: _endOfNextWeek()),
      (label: 'Tháng này', from: _startOfMonth(),     to: _endOfMonth()),
      (label: 'Tháng tới', from: _startOfNextMonth(), to: _endOfNextMonth()),
    ];

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chọn khoảng thời gian',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 3,
              children: presets.map((p) {
                final isSelected = _scheduleLabel == p.label;
                return OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => _scheduleLabel = p.label);
                    _loadSchedule(fromDate: p.from, toDate: p.to);
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : null,
                    foregroundColor: isSelected
                        ? Theme.of(context).colorScheme.onPrimary
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(p.label),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final attendance = _today?.attendance;

    return MobilePageWrapper(
      title: 'Chấm công của tôi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tab switcher
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'attendance',
                  label: Text('Chấm công'),
                  icon: Icon(Icons.timer_outlined),
                ),
                ButtonSegment(
                  value: 'schedule',
                  label: Text('Lịch làm việc'),
                  icon: Icon(Icons.calendar_today_outlined),
                ),
              ],
              selected: {_selectedView},
              onSelectionChanged: (s) => setState(() => _selectedView = s.first),
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: Theme.of(context).colorScheme.primary,
                selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
                visualDensity: VisualDensity.comfortable,
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (_selectedView == 'attendance') ...[
            _buildAttendanceTab(attendance),
          ] else ...[
            _buildScheduleTab(),
          ],
        ],
      ),
    );
  }

  // ── Attendance tab ─────────────────────────────────────────────────────────
  Widget _buildAttendanceTab(AttendanceRecord? attendance) {
    if (_loadingToday) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorToday != null) {
      return MobileCard(
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(_errorToday!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _loadToday,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Today card
        MobileCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _fmtDate(attendance?.attendanceDate) == '--'
                        ? 'Hôm nay'
                        : _fmtDate(attendance?.attendanceDate),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).hintColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (attendance?.shiftName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        attendance!.shiftName!,
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              // Check-in / Check-out / Working hours / Status
              Row(
                children: [
                  Expanded(
                    child: _TimeBox(
                      label: 'Giờ vào',
                      time: _fmtTime(attendance?.checkInTime),
                      color: Colors.green,
                      icon: Icons.login_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimeBox(
                      label: 'Giờ ra',
                      time: _fmtTime(attendance?.checkOutTime),
                      color: Colors.orange,
                      icon: Icons.logout_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _TimeBox(
                      label: 'Giờ công',
                      time: attendance?.workingHours != null
                          ? '${attendance!.workingHours!.toStringAsFixed(1)}h'
                          : '--',
                      color: Colors.purple,
                      icon: Icons.access_time_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatusBox(status: attendance?.status),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Action buttons
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _submitting || attendance?.checkInTime != null
                      ? null
                      : () => _submit(_service.checkIn, 'Check-in thành công!'),
                  icon: const Icon(Icons.login),
                  label: const Text(
                    'Vào ca',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.tonalIcon(
                  onPressed: _submitting ||
                          attendance?.checkInTime == null ||
                          attendance?.checkOutTime != null
                      ? null
                      : () => _submit(_service.checkOut, 'Check-out thành công!'),
                  icon: const Icon(Icons.logout),
                  label: const Text(
                    'Ra ca',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // History section
        MobileCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.history, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Lịch sử chấm công',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: _loadHistory,
                    icon: const Icon(Icons.refresh, size: 18),
                    tooltip: 'Làm mới',
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_loadingHistory)
                const Center(child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ))
              else if (_history.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'Chưa có dữ liệu chấm công',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _history.length > 20 ? 20 : _history.length,
                  separatorBuilder: (_, __) => const Divider(height: 20),
                  itemBuilder: (_, i) {
                    final r = _history[i];
                    final timeStr =
                        '${_fmtTime(r.checkInTime)} → ${_fmtTime(r.checkOutTime)}'
                        '${r.workingHours != null ? ' · ${r.workingHours!.toStringAsFixed(1)}h' : ''}';
                    final info = _statusInfo(r.status);
                    return _HistoryItem(
                      date: _fmtShortDate(r.attendanceDate),
                      time: timeStr,
                      status: info.label,
                      statusColor: info.color,
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Schedule tab ───────────────────────────────────────────────────────────
  Widget _buildScheduleTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Lịch làm việc',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            TextButton.icon(
              onPressed: _showSchedulePicker,
              icon: const Icon(Icons.calendar_month_outlined, size: 18),
              label: Text(_scheduleLabel),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_loadingSchedule)
          const Center(child: CircularProgressIndicator())
        else if (_schedule.isEmpty)
          MobileCard(
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Không có lịch làm việc',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          )
        else
          MobileCard(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _schedule.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final s = _schedule[i];
                final isActive = s.status == 'Active';
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  _fmtShortDate(s.assignmentDate),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _fmtDayLabel(s.assignmentDate),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              children: [
                                if (s.shiftCode != null)
                                  _Chip(
                                    label: s.shiftCode!,
                                    color: Colors.blue,
                                  ),
                                if (s.shiftName != null)
                                  Text(
                                    s.shiftName!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black87,
                                    ),
                                  ),
                                if (s.startTime != null && s.endTime != null)
                                  _Chip(
                                    label:
                                        '${s.startTime!.substring(0, 5)}–${s.endTime!.substring(0, 5)}',
                                    color: Colors.orange,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _Chip(
                        label: isActive ? 'Đang áp dụng' : 'Đã hủy',
                        color: isActive ? Colors.green : Colors.grey,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

// ── Reusable widgets ───────────────────────────────────────────────────────────

class _TimeBox extends StatelessWidget {
  const _TimeBox({
    required this.label,
    required this.time,
    required this.color,
    required this.icon,
  });

  final String label;
  final String time;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 13),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: color.withValues(alpha: 0.8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              time,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBox extends StatelessWidget {
  const _StatusBox({this.status});
  final String? status;

  @override
  Widget build(BuildContext context) {
    final info = _statusInfo(status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: info.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: info.color.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag_outlined, color: info.color, size: 13),
                const SizedBox(width: 4),
                Text(
                  'Trạng thái',
                  style: TextStyle(
                    color: info.color.withValues(alpha: 0.8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              info.label,
              style: TextStyle(
                color: info.color,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({
    required this.date,
    required this.time,
    required this.status,
    required this.statusColor,
  });

  final String date;
  final String time;
  final String status;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(date, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(
                time,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
