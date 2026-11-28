import 'package:flutter_test/flutter_test.dart';
import 'package:calculadora_equipo1/main.dart';

void main() {
  testWidgets('Renderiza la calculadora y evalúa una operación básica',
          (WidgetTester tester) async {
        await tester.pumpWidget(const CalculadoraCientificaApp());

        await tester.tap(find.text('7'));
        await tester.tap(find.text('+'));
        await tester.tap(find.text('3'));
        await tester.tap(find.text('='));
        await tester.pump();

        expect(find.text('10'), findsOneWidget);
      });
}