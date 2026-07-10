// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:e_kost_payment/main.dart';

void main() {
  testWidgets('EKostApp login and redirect smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const EKostApp());

    // Verify we are on the login screen
    expect(find.text('E-KOST'), findsOneWidget);
    expect(find.text('Halo, Rian!'), findsNothing);

    // Tap the 'Penyewa' demo login button
    await tester.tap(find.text('Penyewa'));
    
    // Pump frames to handle future delayed route transitions (300ms + transition)
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Verify that we are successfully logged in and routed to the home screen
    expect(find.text('Halo, Rian!'), findsOneWidget);
  });
}
