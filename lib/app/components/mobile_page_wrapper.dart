import 'package:flutter/material.dart';

class MobilePageWrapper extends StatelessWidget {
  const MobilePageWrapper({
    super.key,
    required this.title,
    required this.child,
    this.headerRight,
  });

  final String title;
  final Widget child;
  final Widget? headerRight;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            ?headerRight,
          ],
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }
}
