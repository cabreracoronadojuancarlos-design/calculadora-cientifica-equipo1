import 'dart:math' as math;

const _funciones = {'sqrt', 'sin', 'cos', 'tan', 'log', 'ln'};
const _constantes = {'e', 'pi', 'ans'};
// el orden importa: los nombres largos primero
const _nombres = ['sqrt', 'sin', 'cos', 'tan', 'log', 'ln', 'pi', 'ans', 'e'];

class EvaluadorMatematico {
  static double evaluar(
      String expresion, {
        bool grados = false,
        double ans = 0,
      }) {
    final tokens = _tokenizar(_normalizar(expresion));
    if (tokens.isEmpty) {
      throw const FormatException('Expresión vacía');
    }
    final parser = _Parser(tokens, grados, ans);
    final resultado = parser.parseExpresion();
    if (!parser.esFin()) {
      throw const FormatException('Token inesperado');
    }
    return resultado;
  }

  static String _normalizar(String input) {
    return input
        .toLowerCase()
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('√', 'sqrt')
        .replaceAll('π', 'pi')
        .replaceAll(' ', '');
  }

  static List<String> _tokenizar(String expr) {
    final tokens = <String>[];
    var i = 0;
    while (i < expr.length) {
      final ch = expr[i];
      if (_esDigitoOPunto(ch)) {
        var j = i;
        while (j < expr.length && _esDigitoOPunto(expr[j])) {
          j++;
        }
        tokens.add(expr.substring(i, j));
        i = j;
      } else if (_esLetra(ch)) {
        final nombre = _nombres.firstWhere(
              (n) => expr.startsWith(n, i),
          orElse: () => throw FormatException('Texto desconocido: $ch'),
        );
        tokens.add(nombre);
        i += nombre.length;
      } else {
        tokens.add(ch);
        i++;
      }
    }
    return _multiplicacionImplicita(tokens);
  }

  // 2(3), (1)(2), 2pi, 3sin(1), pi2... se les mete un * en medio
  static List<String> _multiplicacionImplicita(List<String> tokens) {
    final salida = <String>[];
    for (final t in tokens) {
      if (salida.isNotEmpty && _cierraValor(salida.last) && _abreValor(t)) {
        salida.add('*');
      }
      salida.add(t);
    }
    return salida;
  }

  static bool _cierraValor(String t) =>
      t == ')' || _constantes.contains(t) || double.tryParse(t) != null;

  static bool _abreValor(String t) =>
      t == '(' ||
          _constantes.contains(t) ||
          _funciones.contains(t) ||
          double.tryParse(t) != null;

  static bool _esDigitoOPunto(String ch) {
    final c = ch.codeUnitAt(0);
    return (c >= 48 && c <= 57) || ch == '.';
  }

  static bool _esLetra(String ch) {
    final c = ch.codeUnitAt(0);
    return c >= 97 && c <= 122;
  }
}

class _Parser {
  _Parser(this._tokens, this._grados, this._ans);

  final List<String> _tokens;
  final bool _grados;
  final double _ans;
  int _pos = 0;

  bool esFin() => _pos >= _tokens.length;

  String? get _actual => esFin() ? null : _tokens[_pos];

  bool _consumir(String esperado) {
    if (_actual == esperado) {
      _pos++;
      return true;
    }
    return false;
  }

  // suma y resta
  double parseExpresion() {
    var valor = _parseTermino();
    while (_actual == '+' || _actual == '-') {
      final op = _actual!;
      _pos++;
      final derecho = _parseTermino();
      valor = op == '+' ? valor + derecho : valor - derecho;
    }
    return valor;
  }

  // multiplicación y división
  double _parseTermino() {
    var valor = _parseUnario();
    while (_actual == '*' || _actual == '/') {
      final op = _actual!;
      _pos++;
      final derecho = _parseUnario();
      if (op == '/' && derecho == 0) {
        throw const FormatException('División entre cero');
      }
      valor = op == '*' ? valor * derecho : valor / derecho;
    }
    return valor;
  }

  // el menos va antes que la potencia: -2^2 = -4
  double _parseUnario() {
    if (_consumir('+')) return _parseUnario();
    if (_consumir('-')) return -_parseUnario();
    return _parsePotencia();
  }

  // derecha a izquierda: 2^3^2 = 2^9, y 2^-3 funciona
  double _parsePotencia() {
    final base = _parsePrimario();
    if (_consumir('^')) {
      return math.pow(base, _parseUnario()).toDouble();
    }
    return base;
  }

  double _parsePrimario() {
    final token = _actual;
    if (token == null) {
      throw const FormatException('Fin inesperado');
    }

    if (_consumir('(')) {
      final valor = parseExpresion();
      if (!_consumir(')')) {
        throw const FormatException('Falta paréntesis de cierre');
      }
      return valor;
    }

    switch (token) {
      case 'e':
        _pos++;
        return math.e;
      case 'pi':
        _pos++;
        return math.pi;
      case 'ans':
        _pos++;
        return _ans;
    }

    if (_funciones.contains(token)) {
      _pos++;
      if (!_consumir('(')) {
        throw const FormatException('Falta "(" después de la función');
      }
      final argumento = parseExpresion();
      if (!_consumir(')')) {
        throw const FormatException('Falta ")" en la función');
      }
      return _aplicar(token, argumento);
    }

    final numero = double.tryParse(token);
    if (numero != null) {
      _pos++;
      return numero;
    }

    throw FormatException('Token inválido: $token');
  }

  double _aRadianes(double x) => _grados ? x * math.pi / 180 : x;

  double _aplicar(String fn, double x) {
    switch (fn) {
      case 'sin':
        return math.sin(_aRadianes(x));
      case 'cos':
        return math.cos(_aRadianes(x));
      case 'tan':
        final r = _aRadianes(x);
        if (math.cos(r).abs() < 1e-12) {
          throw const FormatException('tan no está definida aquí');
        }
        return math.tan(r);
      case 'sqrt':
        if (x < 0) throw const FormatException('Raíz de un negativo');
        return math.sqrt(x);
      case 'log':
        if (x <= 0) throw const FormatException('log no definido');
        return math.log(x) / math.ln10;
      case 'ln':
        if (x <= 0) throw const FormatException('ln no definido');
        return math.log(x);
      default:
        throw FormatException('Función desconocida: $fn');
    }
  }
}