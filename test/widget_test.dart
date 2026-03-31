import 'package:flutter_test/flutter_test.dart';
import 'package:waqti/main.dart';

void main() {
  testWidgets('Waqti app loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const WaqtiApp());
    expect(find.text('Waqti · وقتي'), findsOneWidget);
  });
}
