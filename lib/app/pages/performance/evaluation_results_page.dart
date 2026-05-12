import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';

class EvaluationResultsPage extends StatelessWidget {
  const EvaluationResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MobilePageWrapper(
      title: 'Kết quả đánh giá',
      child: MobileCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.insights_outlined),
          title: Text('Kết quả 2026'),
          subtitle: Text('Overall: Meets expectations'),
        ),
      ),
    );
  }
}
