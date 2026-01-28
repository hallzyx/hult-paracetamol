import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:genericos_app/main.dart';

void main() {
  testWidgets('App starts and shows home screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: GenericosApp(),
      ),
    );

    // Verify that the home screen is displayed
    expect(find.text('Genéricos Perú'), findsOneWidget);
    expect(find.text('Escanear Receta'), findsOneWidget);
  });
}
