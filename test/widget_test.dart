import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tasklane/main.dart';

void main() {
  testWidgets('shows the workspace and opens the task editor', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TaskLaneApp());
    await tester.pumpAndSettle();
    expect(find.text('Plan your tasks'), findsOneWidget);
    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();
    expect(find.text('Task title'), findsOneWidget);
  });
}
