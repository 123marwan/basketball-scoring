import 'package:flutter_test/flutter_test.dart';
import 'package:basketball/main.dart';

void main() {
  testWidgets('app builds smoke test', (tester) async {
    await tester.pumpWidget(const SallaScoreApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(SallaScoreApp), findsOneWidget);
  });
}