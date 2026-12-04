import 'package:designs_2/main.dart';
import 'package:designs_2/models/destination.dart';
import 'package:designs_2/models/favorites_model.dart';
import 'package:designs_2/src/widgets/flip_card.dart';
import 'package:designs_2/src/widgets/postcard_deck.dart';
import 'package:designs_2/src/widgets/split_flap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// Las capas de clima animan en bucle, así que en estos tests se avanza un
// tiempo fijo con pump(duración) en lugar de pumpAndSettle.

Widget buildApp() {
  return ChangeNotifierProvider(
    create: (_) => FavoritesModel(),
    child: const MainApp(),
  );
}

/// Tamaño de un teléfono (390 x 844 lógicos).
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Un frame para que arranquen las animaciones recién programadas y luego
/// avanza [ms] milisegundos en pasos de un frame.
Future<void> wait(WidgetTester tester, [int ms = 1000]) async {
  await tester.pump();
  for (var elapsed = 0; elapsed < ms; elapsed += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// Arranca la app y deja que el splash termine.
Future<void> launch(WidgetTester tester) async {
  usePhoneSize(tester);
  await tester.pumpWidget(buildApp());
  expect(find.text('TRAVEL'), findsOneWidget);
  await wait(tester, 3000);
  await wait(tester, 800);
  expect(find.text('¿A dónde vamos?'), findsOneWidget);
}

Finder tabNamed(String label) => find.byKey(ValueKey('tab-$label'));

void main() {
  final first = destinations.first;

  test('toFlapText normaliza tildes y ajusta la longitud', () {
    expect(toFlapText('Bogotá', 8), 'BOGOTA  ');
    expect(toFlapText('El Calafate!', 6), 'EL CAL');
  });

  testWidgets('Splash, favoritos que vuelan y lista animada', (tester) async {
    await launch(tester);

    await tester.tap(find.byTooltip('Guardar en favoritos').first);
    await wait(tester); // vuelo del corazón
    expect(find.text('1'), findsOneWidget); // contador de la pestaña

    await tester.tap(tabNamed('Favoritos'));
    await wait(tester);
    expect(find.text('1 destino guardado'), findsOneWidget);
    expect(find.text(first.tagline), findsOneWidget);

    await tester.tap(find.byTooltip('Quitar de favoritos'));
    await wait(tester);
    expect(find.text('Aún no guardas destinos'), findsOneWidget);

    await tester.tap(find.text('Explorar destinos'));
    await wait(tester);
    expect(find.text('¿A dónde vamos?'), findsOneWidget);
  });

  testWidgets('Tablero de salidas: los letreros llegan al texto final',
      (tester) async {
    await launch(tester);

    await tester.tap(tabNamed('Salidas'));
    await wait(tester, 4000);
    final chars = tester
        .widgetList<SplitFlapChar>(
          find.descendant(
              of: find.byType(SplitFlapText).at(2),
              matching: find.byType(SplitFlapChar)),
        )
        .map((c) => c.char)
        .join();
    expect(chars.trim(), 'CARTAGENA');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Detalle, postales, ruta, asientos y boarding pass',
      (tester) async {
    await launch(tester);

    // Detalle (transición Hero).
    await tester.tap(find.text(first.name));
    await wait(tester);
    expect(find.text(first.tagline), findsOneWidget);

    // Flip card.
    expect(find.text('Por qué ir'), findsNothing);
    await tester.tap(find.byType(FlipCard));
    await wait(tester);
    expect(find.text('Por qué ir'), findsOneWidget);

    // Postales: lanzar la de arriba la manda al fondo.
    await tester.ensureVisible(find.byType(PostcardDeck));
    await tester.fling(
        find.text(first.postcards.first), const Offset(-300, 0), 1500);
    await wait(tester);
    expect(tester.takeException(), isNull);

    // Ruta.
    await tester.ensureVisible(find.text('Ver ruta'));
    await tester.tap(find.text('Ver ruta'));
    await wait(tester, 6000);
    expect(find.text('Ruta a ${first.name}'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNWidgets(first.stops.length));
    await tester.pageBack();
    await wait(tester);

    // Asientos: elegir uno libre y confirmar.
    await tester.ensureVisible(find.text('Elegir asiento'));
    await tester.tap(find.text('Elegir asiento'));
    await wait(tester);
    final freeSeat = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('seat-free-'),
    );
    await tester.tap(freeSeat.first);
    await wait(tester, 500);
    await tester.tap(find.text('Confirmar'));
    await wait(tester, 3000); // transición + impresión

    expect(find.text('SHONGO AIR'), findsOneWidget);
    expect(find.text(first.gate), findsOneWidget);

    // Arrastrar y soltar: vuelve al centro con el resorte.
    final ticket = find.text('SHONGO AIR');
    final before = tester.getCenter(ticket);
    await tester.drag(ticket, const Offset(80, 120));
    await wait(tester, 3000);
    expect((tester.getCenter(ticket) - before).distance, lessThan(1));
  });
}
