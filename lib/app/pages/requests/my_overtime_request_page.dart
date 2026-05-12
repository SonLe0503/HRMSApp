import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';

class MyOvertimeRequestPage extends StatelessWidget {
  const MyOvertimeRequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MobilePageWrapper(
      title: 'Tăng ca của tôi',
      child: MobileCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Tăng ca dự án'),
          subtitle: Text('18:00 - 20:00, 12/05/2026'),
          trailing: Chip(label: Text('Pending')),
        ),
      ),
    );
  }
}
