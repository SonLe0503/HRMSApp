import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';

class MyLeaveRequestPage extends StatelessWidget {
  const MyLeaveRequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MobilePageWrapper(
      title: 'Nghỉ phép của tôi',
      headerRight: FilledButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Tạo'),
      ),
      child: const Column(
        children: [
          MobileCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Nghỉ phép năm'),
              subtitle: Text('12/05/2026 - Đang chờ duyệt'),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
        ],
      ),
    );
  }
}
