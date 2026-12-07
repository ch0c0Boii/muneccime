import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:horoscopeagalar/app.dart';

void main() {
  testWidgets('HoroscopeApp builds a MaterialApp', (WidgetTester tester) async {
    // We pass a simple `home` so the test does not need a real Firebase.
    await tester.pumpWidget(
      const ProviderScope(child: HoroscopeApp(home: Text('smoke'))),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('smoke'), findsOneWidget);
  });
}
