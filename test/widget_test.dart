import 'package:flutter_test/flutter_test.dart';
import 'package:huancayoga_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('muestra la identidad de Huancayoga al iniciar', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HuancayogaApp());
    expect(find.text('Huancayoga'), findsOneWidget);
    expect(find.text('Yoga con esencia andina'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Respira. Conecta.\nVuelve a ti.'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.text('Crear una cuenta'), findsOneWidget);
  });
}
