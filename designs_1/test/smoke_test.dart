import 'package:designs_1/main.dart';
import 'package:designs_1/src/models/pinterest_model.dart';
import 'package:designs_1/src/models/routes_model.dart';
import 'package:designs_1/src/models/slider_model.dart';
import 'package:designs_1/src/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget buildApp() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SliderModel()),
      ChangeNotifierProvider(create: (_) => PinterestModel()),
      ChangeNotifierProvider(create: (_) => AppTheme('light')),
    ],
    child: const MainApp(),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Home lista todas las demos', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();

    expect(find.text('Home Page'), findsOneWidget);
    for (final route in appRoutes) {
      await tester.scrollUntilVisible(find.text(route.title), 100);
      expect(find.text(route.title), findsOneWidget);
    }
  });

  for (final route in appRoutes) {
    testWidgets('La demo "${route.title}" abre sin errores', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pump();

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed(route.routeNamed);
      // Algunas demos tienen animaciones infinitas: avanzar tiempo fijo
      // en lugar de pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(tester.takeException(), isNull);
    });
  }
}
