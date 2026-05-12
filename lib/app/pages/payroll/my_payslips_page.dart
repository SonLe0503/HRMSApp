import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';

class MyPayslipsPage extends StatelessWidget {
  const MyPayslipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MobilePageWrapper(
      title: 'Phiếu lương của tôi',
      child: MobileCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.payments_outlined),
          title: Text('Kỳ lương 05/2026'),
          subtitle: Text('Net pay: 18,500,000 VND'),
          trailing: Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
