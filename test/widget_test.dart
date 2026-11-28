import 'package:flutter_test/flutter_test.dart';
import 'package:calculadora_equipo1/main.dart';

void main() {
  testWidgets('La calculadora muestra el título y el cero inicial',
          (WidgetTester tester) async {
        await tester.pumpWidget(const MiCalculadoraApp());
        expect(find.text('Mi calculadora, Equipo 1.'), findsOneWidget);
        expect(find.text('0'), findsWidgets);
      });
}