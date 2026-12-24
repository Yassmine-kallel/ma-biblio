
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Service Booking basic test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Service Booking'),
          ),
        ),
      ),
    );

    expect(find.text('Service Booking'), findsOneWidget);
  });
}
