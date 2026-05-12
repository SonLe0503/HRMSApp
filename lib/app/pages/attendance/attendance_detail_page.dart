import 'package:flutter/material.dart';

class AttendanceDetailPage extends StatelessWidget {
  const AttendanceDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Attendance detail',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text('Route param id = $id'),
      ],
    );
  }
}
