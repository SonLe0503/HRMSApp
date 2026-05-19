import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/pages/attendance/my_attendance_page.dart';
import '../app/pages/auth/sign_in_page.dart';
import '../app/pages/face_registration/face_registration_page.dart';
import '../app/pages/payroll/my_payslips_page.dart';
import '../app/pages/performance/evaluation_list_page.dart';
import '../app/pages/performance/evaluation_results_page.dart';
import '../app/pages/profile/my_profile_page.dart';
import '../app/pages/requests/my_leave_request_page.dart';
import '../app/pages/requests/my_overtime_request_page.dart';
import '../app/pages/requests/my_resignation_page.dart';
import '../app/pages/tasks/manage_task_page.dart';
import '../app/pages/not_found_page.dart';
import '../services/auth/auth_service.dart';
import '../services/auth/auth_user.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const myAttendance = '/attendance/my';
  static const manageTask = '/manage-task';
  static const myLeaveRequest = '/leave/my';
  static const myOvertimeRequest = '/overtime/my';
  static const myResignationRequest = '/resignation/my';
  static const myPayslips = '/payroll/my-payslips';
  static const evaluationList = '/performance/evaluations';
  static const myEvaluationResults = '/performance/my-results';
  static const myProfile = '/my-profile';
  static const manageFaceRegistration = '/hr/manage-face-registration';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  errorBuilder: (context, state) => const NotFoundPage(),
  routes: [
    GoRoute(
      path: AppRoutes.login,
      name: 'login',
      builder: (context, state) => const SignInPage(),
    ),
    ShellRoute(
      builder: (context, state, child) => MobileShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.myAttendance,
          name: 'my-attendance',
          builder: (context, state) => const MyAttendancePage(),
        ),
        GoRoute(
          path: AppRoutes.myLeaveRequest,
          name: 'my-leave-request',
          builder: (context, state) => const MyLeaveRequestPage(),
        ),
        GoRoute(
          path: AppRoutes.myOvertimeRequest,
          name: 'my-overtime-request',
          builder: (context, state) => const MyOvertimeRequestPage(),
        ),
        GoRoute(
          path: AppRoutes.myResignationRequest,
          name: 'my-resignation-request',
          builder: (context, state) => const MyResignationPage(),
        ),
        GoRoute(
          path: AppRoutes.manageTask,
          name: 'manage-task',
          builder: (context, state) => const ManageTaskPage(),
        ),
        GoRoute(
          path: AppRoutes.myPayslips,
          name: 'my-payslips',
          builder: (context, state) => const MyPayslipsPage(),
        ),
        GoRoute(
          path: AppRoutes.evaluationList,
          name: 'evaluation-list',
          builder: (context, state) => const EvaluationListPage(),
        ),
        GoRoute(
          path: AppRoutes.myEvaluationResults,
          name: 'my-evaluation-results',
          builder: (context, state) => const EvaluationResultsPage(),
        ),
        GoRoute(
          path: AppRoutes.myProfile,
          name: 'my-profile',
          builder: (context, state) => const MyProfilePage(),
        ),
        GoRoute(
          path: AppRoutes.manageFaceRegistration,
          name: 'manage-face-registration',
          builder: (context, state) => const FaceRegistrationPage(),
        ),
      ],
    ),
  ],
);

class MobileShell extends StatefulWidget {
  const MobileShell({super.key, required this.child});

  final Widget child;

  @override
  State<MobileShell> createState() => _MobileShellState();
}

enum _ActiveSheet { request, payroll }

class _MobileShellState extends State<MobileShell> {
  final _authService = AuthService();
  AuthUser? _user;
  _ActiveSheet? _activeSheet;
  Future<void>? _activeSheetFuture;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _authService.currentUser();
    if (!mounted) return;
    setState(() => _user = user);
  }

  bool _isHRRole(String? role) {
    final r = role?.toUpperCase();
    return r == 'HR' || r == 'MANAGE';
  }

  static const _hrAllowedRoutes = {
    AppRoutes.myAttendance,
    AppRoutes.manageFaceRegistration,
    AppRoutes.myProfile,
  };

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final isHR = _isHRRole(user?.role);
    final location = GoRouterState.of(context).uri.path;

    if (isHR && !_hrAllowedRoutes.any((r) => location == r || location.startsWith('$r/'))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoutes.myAttendance);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PeopleCore',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                user == null
                    ? 'U'
                    : user.userName.isNotEmpty
                        ? user.userName[0].toUpperCase()
                        : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  context.go(AppRoutes.myProfile);
                case 'change-password':
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('TODO: Đổi mật khẩu')),
                  );
                case 'logout':
                  AuthService().logout();
                  context.go(AppRoutes.login);
              }
            },
            itemBuilder: (context) => [
              if (user?.employeeId != null)
                const PopupMenuItem(value: 'profile', child: Text('Hồ sơ của tôi')),
              const PopupMenuItem(value: 'change-password', child: Text('Đổi mật khẩu')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'logout', child: Text('Đăng xuất')),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(child: widget.child),
      bottomNavigationBar: isHR
          ? _buildHRNavBar(context, location)
          : _buildEmployeeNavBar(context, location),
    );
  }

  // ── HR / MANAGE: 2 tabs ────────────────────────────────────────────────────

  Widget _buildHRNavBar(BuildContext context, String location) {
    final selectedIndex =
        location.startsWith(AppRoutes.manageFaceRegistration) ? 1 : 0;
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            context.go(AppRoutes.myAttendance);
          case 1:
            context.go(AppRoutes.manageFaceRegistration);
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.schedule_outlined),
          selectedIcon: Icon(Icons.schedule),
          label: 'Chấm công',
        ),
        NavigationDestination(
          icon: Icon(Icons.camera_alt_outlined),
          selectedIcon: Icon(Icons.camera_alt),
          label: 'Khuôn mặt',
        ),
      ],
    );
  }

  // ── EMPLOYEE: 5 tabs ───────────────────────────────────────────────────────

  Widget _buildEmployeeNavBar(BuildContext context, String location) {
    return NavigationBar(
      selectedIndex: _employeeSelectedIndex(location),
      onDestinationSelected: (index) async {
        final goRouter = GoRouter.of(context);
        switch (index) {
          case 0:
            await _closeActiveSheet();
            if (mounted) goRouter.go(AppRoutes.myAttendance);
          case 1:
            if (_activeSheet == _ActiveSheet.request) return;
            await _closeActiveSheet();
            if (mounted) _showRequestSheet();
          case 2:
            await _closeActiveSheet();
            if (mounted) goRouter.go(AppRoutes.manageTask);
          case 3:
            if (_activeSheet == _ActiveSheet.payroll) return;
            await _closeActiveSheet();
            if (mounted) _showPayrollSheet();
          case 4:
            await _closeActiveSheet();
            if (mounted) goRouter.go(AppRoutes.myProfile);
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.schedule_outlined),
          selectedIcon: Icon(Icons.schedule),
          label: 'Chấm công',
        ),
        NavigationDestination(
          icon: Icon(Icons.description_outlined),
          selectedIcon: Icon(Icons.description),
          label: 'Đơn từ',
        ),
        NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          selectedIcon: Icon(Icons.groups),
          label: 'Công việc',
        ),
        NavigationDestination(
          icon: Icon(Icons.account_balance_wallet_outlined),
          selectedIcon: Icon(Icons.account_balance_wallet),
          label: 'Lương',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Tôi',
        ),
      ],
    );
  }

  int _employeeSelectedIndex(String location) {
    if (_requestRoutes.contains(location)) return 1;
    if (location.startsWith(AppRoutes.manageTask)) return 2;
    if (_payrollRoutes.contains(location)) return 3;
    if (location.startsWith(AppRoutes.myProfile)) return 4;
    return 0;
  }

  static const _requestRoutes = {
    AppRoutes.myLeaveRequest,
    AppRoutes.myOvertimeRequest,
    AppRoutes.myResignationRequest,
  };

  static const _payrollRoutes = {
    AppRoutes.myPayslips,
    AppRoutes.evaluationList,
    AppRoutes.myEvaluationResults,
  };

  // Pop và await đúng future của sheet để đảm bảo animation đóng hoàn tất
  Future<void> _closeActiveSheet() async {
    if (_activeSheet == null || _activeSheetFuture == null) return;
    Navigator.of(context).pop();
    await _activeSheetFuture;
  }

  void _showRequestSheet() {
    setState(() => _activeSheet = _ActiveSheet.request);
    _activeSheetFuture = showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _MobileActionSheet(
        title: 'Đơn từ',
        items: [
          _SheetRouteItem(
            icon: Icons.calendar_month_outlined,
            label: 'Nghỉ phép của tôi',
            path: AppRoutes.myLeaveRequest,
          ),
          _SheetRouteItem(
            icon: Icons.access_time,
            label: 'Tăng ca của tôi',
            path: AppRoutes.myOvertimeRequest,
          ),
          _SheetRouteItem(
            icon: Icons.badge_outlined,
            label: 'Đơn thôi việc',
            path: AppRoutes.myResignationRequest,
          ),
        ],
      ),
    )..whenComplete(() {
        if (mounted) {
          setState(() {
            _activeSheet = null;
            _activeSheetFuture = null;
          });
        }
      });
  }

  void _showPayrollSheet() {
    setState(() => _activeSheet = _ActiveSheet.payroll);
    _activeSheetFuture = showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _MobileActionSheet(
        title: 'Lương & Đánh giá',
        items: [
          _SheetRouteItem(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Phiếu lương của tôi',
            path: AppRoutes.myPayslips,
          ),
          _SheetRouteItem(
            icon: Icons.assignment_outlined,
            label: 'Phiếu đánh giá của tôi',
            path: AppRoutes.evaluationList,
          ),
          _SheetRouteItem(
            icon: Icons.apps_outlined,
            label: 'Kết quả đánh giá',
            path: AppRoutes.myEvaluationResults,
          ),
        ],
      ),
    )..whenComplete(() {
        if (mounted) {
          setState(() {
            _activeSheet = null;
            _activeSheetFuture = null;
          });
        }
      });
  }
}

class _MobileActionSheet extends StatelessWidget {
  const _MobileActionSheet({required this.title, required this.items});

  final String title;
  final List<_SheetRouteItem> items;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...items.map(
              (item) => ListTile(
                leading: Icon(item.icon),
                title: Text(item.label),
                onTap: () {
                  Navigator.of(context).pop();
                  context.go(item.path);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetRouteItem {
  const _SheetRouteItem({
    required this.icon,
    required this.label,
    required this.path,
  });

  final IconData icon;
  final String label;
  final String path;
}
