import 'package:flutter_test/flutter_test.dart';

import 'package:peoplecore_mobile/app/app.dart';

void main() {
  testWidgets('App renders login route', (WidgetTester tester) async {
    await tester.pumpWidget(const App());

    expect(find.text('PeopleCore'), findsOneWidget);
    expect(find.text('HRMS mobile client'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
  });
}
