import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_aplication1/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('welcome opens login and registration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Tu salud, más cerca'), findsOneWidget);
    await tester.tap(find.byKey(const Key('welcome-login')));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenido de nuevo'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('welcome-register')));
    await tester.pumpAndSettle();
    expect(find.text('Crear cuenta'), findsOneWidget);
  });
}
