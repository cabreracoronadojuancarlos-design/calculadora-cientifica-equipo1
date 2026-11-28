import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:calculadora_equipo1/main.dart';

void main() {
      testWidgets('Renderiza la app, evalúa una operación y limpia con C',
              (WidgetTester tester) async {
                await tester.pumpWidget(const CalculadoraCientificaApp());

                final pantallaResultado = find.byKey(const Key('resultado_display'));
                expect(pantallaResultado, findsOneWidget);

                await tester.tap(find.text('7'));
                await tester.tap(find.text('+'));
                await tester.tap(find.text('3'));
                await tester.tap(find.text('='));
                await tester.pump();

                expect(
                      tester.widget<Text>(pantallaResultado).data,
                      '10',
                );

                await tester.tap(find.text('C'));
                await tester.pump();

                expect(
                      tester.widget<Text>(pantallaResultado).data,
                      '0',
                );
          });
}