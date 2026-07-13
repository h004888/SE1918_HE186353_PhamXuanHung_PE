import 'package:flutter_test/flutter_test.dart';

import 'package:user_manager_exam_standard/main.dart';

void main() {
  testWidgets('App renders UserListScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const UserManagerApp());
    expect(find.text('User Manager'), findsOneWidget);
  });
}
