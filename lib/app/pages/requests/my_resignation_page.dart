import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';

class MyResignationPage extends StatelessWidget {
  const MyResignationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MobilePageWrapper(
      title: 'Đơn thôi việc',
      child: MobileCard(child: Text('Chưa có đơn thôi việc nào.')),
    );
  }
}
