import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../layout/router.dart';
import '../../../services/api/api_exception.dart';
import '../../../services/auth/auth_service.dart';
import '../../../services/auth/auth_user.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _authService = AuthService();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _loading = true);

    try {
      final authUser = await _authService.login(
        login: _loginController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      final destination = _getDestinationRoute(authUser);
      context.go(destination);
    } on ApiException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('Không đăng nhập được. Kiểm tra backend hoặc kết nối mạng.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _getDestinationRoute(AuthUser user) {
    final role = user.role.toLowerCase();
    final positionName = user.positionName.toLowerCase();

    if (role.contains('hr') || positionName.contains('hr')) {
      return AppRoutes.manageFaceRegistration;
    }

    if (role.contains('admin') || role.contains('manager') || user.isTopLevel) {
      return AppRoutes.manageTask;
    }

    return AppRoutes.myAttendance;
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                'PeopleCore',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'HRMS mobile client',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _loginController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Tài khoản',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: true,
                onSubmitted: (_) => _loading ? null : _login(),
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loading ? null : _login,
                child: _loading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Đăng nhập'),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
