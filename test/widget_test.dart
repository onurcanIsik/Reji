import 'package:flutter_test/flutter_test.dart';
import 'package:reji/main.dart';

void main() {
  testWidgets('shows the home screen', (tester) async {
    await tester.pumpWidget(MyApp());

    expect(find.text('Hello World'), findsOneWidget);
  });
}
