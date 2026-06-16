import 'package:flutter_test/flutter_test.dart';
import 'package:nordveil_vpn/main.dart';

void main() {
  testWidgets('NordVeil app routes from splash to onboarding', (tester) async {
    await tester.pumpWidget(const NordVeilApp());

    expect(find.text('NordVeil'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump();

    expect(find.text('Military-Grade Encryption'), findsOneWidget);
  });
}
