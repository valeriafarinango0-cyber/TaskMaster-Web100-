import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('la app arranca mostrando la vista de login', (tester) async {
    await tester.pumpWidget(const TaskMasterApp());

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.text('¿No tienes cuenta? Regístrate'), findsOneWidget);
  });

  testWidgets('permite alternar a la vista de registro', (tester) async {
    await tester.pumpWidget(const TaskMasterApp());

    await tester.tap(find.text('¿No tienes cuenta? Regístrate'));
    await tester.pump();

    expect(find.text('Crear cuenta'), findsOneWidget);
    expect(find.text('Registrarme'), findsOneWidget);
  });
}
