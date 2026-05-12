import 'package:flutter/material.dart';

import '../../components/info_row.dart';
import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';
import '../../../services/auth/auth_service.dart';
import '../../../services/auth/auth_user.dart';

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({super.key});

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  final _authService = AuthService();
  AuthUser? _user;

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

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return MobilePageWrapper(
      title: 'Hồ sơ của tôi',
      child: Column(
        children: [
          MobileCard(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    user == null ? 'U' : user.userName.isNotEmpty ? user.userName[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.userName ?? 'Unknown User',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(user?.role ?? 'Employee'),
                const SizedBox(height: 8),
                const Chip(label: Text('Đang làm việc')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MobileCard(
            child: Column(
              children: [
                InfoRow(label: 'User ID', value: user?.userId ?? '-'),
                const Divider(height: 1),
                InfoRow(label: 'Role', value: user?.role ?? '-'),
                const Divider(height: 1),
                InfoRow(label: 'Position', value: user?.positionName ?? '-'),
                const Divider(height: 1),
                InfoRow(label: 'Employee ID', value: user?.employeeId?.toString() ?? '-'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
