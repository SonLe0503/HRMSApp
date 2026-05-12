import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';

class ManageTaskPage extends StatelessWidget {
  const ManageTaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MobilePageWrapper(
      title: 'Công việc',
      child: Column(
        children: [
          MobileCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.task_alt),
              title: Text('Hoàn tất báo cáo tuần'),
              subtitle: Text('Hạn: 17/05/2026'),
              trailing: Chip(label: Text('Open')),
            ),
          ),
        ],
      ),
    );
  }
}
