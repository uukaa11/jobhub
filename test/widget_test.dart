import 'package:flutter_test/flutter_test.dart';
import 'package:jobhub/main.dart';

void main() {
  testWidgets('JobHub app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const JobHubApp());

    expect(find.text('JobHub'), findsWidgets);
  });
}