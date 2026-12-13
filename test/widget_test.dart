import 'package:flutter_test/flutter_test.dart';
import 'package:fish_feeder_app/main.dart';

void main() {
  testWidgets('App renders main dashboard title', (WidgetTester tester) async {
    await tester.pumpWidget(const FishFeederApp());
    expect(find.text('Pakan Ikan Otomatis'), findsOneWidget);
  });
}
