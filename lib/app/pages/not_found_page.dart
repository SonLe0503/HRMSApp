import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../layout/router.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go(AppRoutes.myAttendance),
              child: const Text('Back to attendance'),
            ),
          ],
        ),
      ),
    );
  }
}
