import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huancayoga_app/admin/admin_dashboard.dart';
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

  testWidgets('el cierre de sesión admin respeta la zona segura inferior', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 32);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MaterialApp(home: AdminDashboard()));
    expect(find.byTooltip('Cerrar sesión'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final logoutItem = find.text('Cerrar sesión');
    final logout = tester.getRect(logoutItem);
    expect(
      find.ancestor(of: logoutItem, matching: find.byType(SafeArea)),
      findsAtLeastNWidgets(1),
    );
    expect(logout.bottom, lessThan(tester.view.physicalSize.height));
  });
}
