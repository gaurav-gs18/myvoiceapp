import 'package:flutter_test/flutter_test.dart';
import 'package:myvoiceapp/main.dart';

void main() {
  testWidgets('App starts without error', (WidgetTester tester) async {
    await tester.pumpWidget(const MyVoiceApp());
    expect(find.text('MyVoice Assistant'), findsOneWidget);
  });
}
