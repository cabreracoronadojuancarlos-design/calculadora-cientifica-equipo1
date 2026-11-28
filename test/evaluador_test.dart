import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

// OJO: cambia "calculadora_cientifica" por el nombre que tengas en pubspec.yaml
import 'package:calculadora_equipo1/evaluador.dart';

double ev(String s, {bool grados = false, double ans = 0}) =>
    EvaluadorMatematico.evaluar(s, grados: grados, ans: ans);

void main() {
  group('operaciones básicas', () {
    test('precedencia', () => expect(ev('2+3×4'), 14));
    test('paréntesis', () => expect(ev('(2+3)×4'), 20));
    test('división', () => expect(ev('10÷4'), 2.5));
    test('decimales', () => expect(ev('0.5+0.25'), 0.75));
  });

  group('menos y potencia', () {
    test('-2^2', () => expect(ev('-2^2'), -4));
    test('2^-3', () => expect(ev('2^-3'), 0.125));
    test('2^3^2', () => expect(ev('2^3^2'), 512));
    test('resta con negativo', () => expect(ev('5--2'), 7));
  });

  group('multiplicación implícita', () {
    test('2(3+4)', () => expect(ev('2(3+4)'), 14));
    test('(1+2)(3+4)', () => expect(ev('(1+2)(3+4)'), 21));
    test('2π', () => expect(ev('2π'), closeTo(2 * math.pi, 1e-12)));
    test('π2', () => expect(ev('π2'), closeTo(2 * math.pi, 1e-12)));
    test('2e', () => expect(ev('2e'), closeTo(2 * math.e, 1e-12)));
    test('e2', () => expect(ev('e2'), closeTo(2 * math.e, 1e-12)));
    test('(2)sin(0)', () => expect(ev('(2)sin(0)'), 0));
    test('3sin(0)+1', () => expect(ev('3sin(0)+1'), 1));
  });

  group('funciones', () {
    test('log base 10', () => expect(ev('log(1000)'), closeTo(3, 1e-9)));
    test('ln', () => expect(ev('ln(e)'), closeTo(1, 1e-12)));
    test('raíz', () => expect(ev('√(16)'), 4));
    test('sin en radianes', () => expect(ev('sin(π÷2)'), closeTo(1, 1e-12)));
    test('sin en grados', () => expect(ev('sin(30)', grados: true), closeTo(0.5, 1e-12)));
    test('cos en grados', () => expect(ev('cos(60)', grados: true), closeTo(0.5, 1e-12)));
    test('ans', () => expect(ev('ans×2', ans: 7), 14));
  });

  group('errores', () {
    test('división entre cero', () {
      expect(() => ev('1÷0'), throwsFormatException);
    });
    test('paréntesis sin cerrar', () {
      expect(() => ev('(2+3'), throwsFormatException);
    });
    test('paréntesis de más', () {
      expect(() => ev('2+3)'), throwsFormatException);
    });
    test('raíz negativa', () {
      expect(() => ev('√(-4)'), throwsFormatException);
    });
    test('log de cero', () {
      expect(() => ev('log(0)'), throwsFormatException);
    });
    test('tan(90°)', () {
      expect(() => ev('tan(90)', grados: true), throwsFormatException);
    });
    test('operador solo', () {
      expect(() => ev('2+'), throwsFormatException);
    });
    test('vacía', () {
      expect(() => ev(''), throwsFormatException);
    });
    test('texto raro', () {
      expect(() => ev('2+x'), throwsFormatException);
    });
    test('dos puntos', () {
      expect(() => ev('1.2.3'), throwsFormatException);
    });
  });
}