import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// OJO: cambia "calculadora_cientifica" por el nombre que tengas en pubspec.yaml
import 'package:calculadora_equipo1/main.dart';

Future<void> teclear(WidgetTester tester, List<String> teclas) async {
  for (final t in teclas) {
    await tester.tap(find.widgetWithText(InkWell, t));
    await tester.pump();
  }
}

String pantalla(WidgetTester tester) {
  return tester.widget<Text>(find.byKey(const Key('resultado_display'))).data!;
}

void main() {
  testWidgets('arranca en 0', (tester) async {
    await tester.pumpWidget(const CalculadoraCientificaApp());
    expect(pantalla(tester), '0');
  });

  testWidgets('2+3×4 da 14', (tester) async {
    await tester.pumpWidget(const CalculadoraCientificaApp());
    await teclear(tester, ['2', '+', '3', '×', '4', '=']);
    expect(pantalla(tester), '14');
  });

  testWidgets('1÷0 muestra Error', (tester) async {
    await tester.pumpWidget(const CalculadoraCientificaApp());
    await teclear(tester, ['1', '÷', '0', '=']);
    expect(pantalla(tester), 'Error');
  });

  testWidgets('seguir operando con el resultado', (tester) async {
    await tester.pumpWidget(const CalculadoraCientificaApp());
    await teclear(tester, ['5', '+', '5', '=', '×', '3', '=']);
    expect(pantalla(tester), '30');
  });

  testWidgets('sin(30) en grados da 0.5', (tester) async {
    await tester.pumpWidget(const CalculadoraCientificaApp());
    await teclear(tester, ['RAD', 'sin', '3', '0', ')', '=']);
    expect(pantalla(tester), '0.5');
  });
}