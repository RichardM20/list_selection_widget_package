import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the single selection demo', (tester) async {
    await tester.pumpWidget(const App());
    await tester.tap(find.text('Single selection'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
