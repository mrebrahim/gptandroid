import 'package:flutter_test/flutter_test.dart';
import 'package:smart_sort_app/main.dart';

void main() {
  testWidgets('shows the first playable puzzle', (tester) async {
    await tester.pumpWidget(const SmartSortApp());
    expect(find.text('Smart Sort'), findsOneWidget);
    expect(find.text('PUZZLE 1 / 5'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });
}
