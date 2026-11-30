import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_projects/main.dart';

void main() {
  testWidgets('EsenApp démarre', (WidgetTester tester) async {
    await tester.pumpWidget(const EsenApp());
    expect(find.byType(EsenApp), findsOneWidget);
  });
}