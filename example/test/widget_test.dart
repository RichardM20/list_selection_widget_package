import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the checkout form validates', (tester) async {
    await tester.pumpWidget(const App());
    await tester.tap(find.text('Checkout form'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Place order'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a shipping method'), findsOneWidget);

    await tester.tap(find.text('Shipping method'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Express'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Place order'));
    await tester.pumpAndSettle();
    expect(find.text('Order placed'), findsOneWidget);
  });
}
