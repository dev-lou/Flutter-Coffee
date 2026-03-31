import 'package:flutter_test/flutter_test.dart';
import 'package:brew_and_co/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BrewAndCo());
    expect(find.text('Brew & Co.'), findsWidgets);
  });
}
