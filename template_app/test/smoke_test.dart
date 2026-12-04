import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:template_app/main.dart';
import 'package:template_app/models/global_model.dart';

void main() {
  testWidgets('La plantilla arranca en Home sin errores', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider(create: (_) => GlobalProvider())],
        child: const MainApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(Scaffold), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
