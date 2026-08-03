import 'package:flutter_test/flutter_test.dart';
import 'package:serialization_app/main.dart';

void main() {
  testWidgets('App starts on splash screen', (tester) async {
    await tester.pumpWidget(const SerializationApp());
    expect(find.text('GPS Serialization Lab'), findsOneWidget);
    expect(find.text('JSON vs Protocol Buffers'), findsOneWidget);
    // Complete the splash navigation timer so no pending timers remain.
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.text('JSON Data'), findsOneWidget);
  });
}
