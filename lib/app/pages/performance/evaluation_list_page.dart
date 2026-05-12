import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';

class EvaluationListPage extends StatelessWidget {
  const EvaluationListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MobilePageWrapper(
      title: 'Phiếu đánh giá của tôi',
      child: MobileCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.assignment_outlined),
          title: Text('Đánh giá quý II'),
          subtitle: Text('Cần hoàn thành trước 30/06/2026'),
        ),
      ),
    );
  }
}
