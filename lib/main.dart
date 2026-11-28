import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const CalculadoraCientificaApp());
}

class CalculadoraCientificaApp extends StatelessWidget {
  const CalculadoraCientificaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora Científica',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0F14),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF64748B),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const CalculadoraScreen(),
    );
  }
}

class CalculadoraScreen extends StatefulWidget {
  const CalculadoraScreen({super.key});

  @override
  State<CalculadoraScreen> createState() => _CalculadoraScreenState();
}

class _CalculadoraScreenState extends State<CalculadoraScreen> {
  String _expresion = '';
  String _resultado = '0';
  String _ultimoResultado = '';
  bool _esError = false;

  void _agregarToken(String token) {
    setState(() {
      if (_esError) {
        _expresion = '';
        _resultado = '0';
        _esError = false;
      }
      _expresion += token;
    });
  }

  void _limpiarTodo() {
    setState(() {
      _expresion = '';
      _resultado = '0';
      _esError = false;
    });
  }

  void _borrarUltimo() {
    setState(() {
      if (_esError) {
        _limpiarTodo();
        return;
      }
      if (_expresion.isNotEmpty) {
        _expresion = _expresion.substring(0, _expresion.length - 1);
      }
    });
  }

  void _insertarAns() {
    if (_ultimoResultado.isNotEmpty) {
      _agregarToken(_ultimoResultado);
    }
  }

  void _evaluar() {
    if (_expresion.trim().isEmpty) return;
    try {
      final valor = EvaluadorMatematico.evaluar(_expresion);
      final formateado = _formatearNumero(valor);
      setState(() {
        _resultado = formateado;
        _ultimoResultado = formateado;
        _esError = false;
      });
    } catch (_) {
      setState(() {
        _resultado = 'Error';
        _esError = true;
      });
    }
  }

  String _formatearNumero(double valor) {
    if (valor.isNaN || valor.isInfinite) {
      throw const FormatException('Resultado no válido');
    }
    if ((valor - valor.roundToDouble()).abs() < 1e-11 &&
        valor.abs() < 1e15) {
      return valor.round().toString();
    }
    final texto = valor.toStringAsPrecision(10);
    return double.parse(texto).toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _buildPantalla(),
                  const SizedBox(height: 12),
                  _buildFilaCientificaSuperior(),
                  const SizedBox(height: 8),
                  _buildFilaCientificaSecundaria(),
                  const SizedBox(height: 12),
                  Expanded(child: _buildTecladoErgonomico()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPantalla() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF141A23),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2A3444)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              _expresion.isEmpty ? ' ' : _expresion,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF8C9BB0),
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              _resultado,
              key: const Key('resultado_display'),
              maxLines: 1,
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: _esError
                    ? const Color(0xFFE2E8F0)
                    : const Color(0xFFF8FAFC),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilaCientificaSuperior() {
    const funciones = ['sin(', 'cos(', 'tan(', '√('];
    return Row(
      children: funciones.map((fn) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildBoton(
              etiqueta: fn.replaceAll('(', ''),
              onPressed: () => _agregarToken(fn),
              fondo: const Color(0xFF18202C),
              textoColor: const Color(0xFFB8C4D4),
              alto: 42,
              tamanoFuente: 14,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFilaCientificaSecundaria() {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildBoton(
              etiqueta: 'log',
              onPressed: () => _agregarToken('log('),
              fondo: const Color(0xFF18202C),
              textoColor: const Color(0xFFB8C4D4),
              alto: 42,
              tamanoFuente: 14,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildBoton(
              etiqueta: 'ln',
              onPressed: () => _agregarToken('ln('),
              fondo: const Color(0xFF18202C),
              textoColor: const Color(0xFFB8C4D4),
              alto: 42,
              tamanoFuente: 14,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildBoton(
              etiqueta: 'π',
              onPressed: () => _agregarToken('π'),
              fondo: const Color(0xFF18202C),
              textoColor: const Color(0xFFCBD5E1),
              alto: 42,
              tamanoFuente: 15,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildBoton(
              etiqueta: 'e',
              onPressed: () => _agregarToken('e'),
              fondo: const Color(0xFF18202C),
              textoColor: const Color(0xFFCBD5E1),
              alto: 42,
              tamanoFuente: 15,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTecladoErgonomico() {
    final filas = [
      [
        _TeclaConfig(
          etiqueta: 'C',
          fondo: const Color(0xFF475569),
          borde: const Color(0xFF94A3B8),
          textoColor: const Color(0xFFF8FAFC),
          onTap: _limpiarTodo,
        ),
        _TeclaConfig(
          etiqueta: 'DEL',
          fondo: const Color(0xFF334155),
          borde: const Color(0xFF64748B),
          textoColor: const Color(0xFFE2E8F0),
          onTap: _borrarUltimo,
        ),
        _TeclaConfig(
          etiqueta: '(',
          fondo: const Color(0xFF1B2432),
          textoColor: const Color(0xFFCBD5E1),
          onTap: () => _agregarToken('('),
        ),
        _TeclaConfig(
          etiqueta: ')',
          fondo: const Color(0xFF1B2432),
          textoColor: const Color(0xFFCBD5E1),
          onTap: () => _agregarToken(')'),
        ),
      ],
      [
        _TeclaConfig(
          etiqueta: '7',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('7'),
        ),
        _TeclaConfig(
          etiqueta: '8',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('8'),
        ),
        _TeclaConfig(
          etiqueta: '9',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('9'),
        ),
        _TeclaConfig(
          etiqueta: '÷',
          fondo: const Color(0xFF2B384B),
          textoColor: const Color(0xFFE2E8F0),
          onTap: () => _agregarToken('÷'),
        ),
      ],
      [
        _TeclaConfig(
          etiqueta: '4',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('4'),
        ),
        _TeclaConfig(
          etiqueta: '5',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('5'),
        ),
        _TeclaConfig(
          etiqueta: '6',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('6'),
        ),
        _TeclaConfig(
          etiqueta: '×',
          fondo: const Color(0xFF2B384B),
          textoColor: const Color(0xFFE2E8F0),
          onTap: () => _agregarToken('×'),
        ),
      ],
      [
        _TeclaConfig(
          etiqueta: '1',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('1'),
        ),
        _TeclaConfig(
          etiqueta: '2',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('2'),
        ),
        _TeclaConfig(
          etiqueta: '3',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('3'),
        ),
        _TeclaConfig(
          etiqueta: '-',
          fondo: const Color(0xFF2B384B),
          textoColor: const Color(0xFFE2E8F0),
          onTap: () => _agregarToken('-'),
        ),
      ],
      [
        _TeclaConfig(
          etiqueta: 'ANS',
          fondo: const Color(0xFF1B2432),
          textoColor: const Color(0xFFCBD5E1),
          tamanoFuente: 15,
          onTap: _insertarAns,
        ),
        _TeclaConfig(
          etiqueta: '0',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('0'),
        ),
        _TeclaConfig(
          etiqueta: '.',
          fondo: const Color(0xFF222C3B),
          textoColor: const Color(0xFFF1F5F9),
          onTap: () => _agregarToken('.'),
        ),
        _TeclaConfig(
          etiqueta: '+',
          fondo: const Color(0xFF2B384B),
          textoColor: const Color(0xFFE2E8F0),
          onTap: () => _agregarToken('+'),
        ),
      ],
    ];

    return Column(
      children: [
        ...filas.map((fila) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: fila.map((tecla) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _buildBoton(
                        etiqueta: tecla.etiqueta,
                        onPressed: tecla.onTap,
                        fondo: tecla.fondo,
                        borde: tecla.borde,
                        textoColor: tecla.textoColor,
                        tamanoFuente: tecla.tamanoFuente,
                        expandido: true,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        }),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _buildBoton(
                  etiqueta: '^',
                  onPressed: () => _agregarToken('^'),
                  fondo: const Color(0xFF2B384B),
                  textoColor: const Color(0xFFE2E8F0),
                  alto: 54,
                  tamanoFuente: 20,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _buildBoton(
                  etiqueta: '=',
                  onPressed: _evaluar,
                  fondo: const Color(0xFF94A3B8),
                  borde: const Color(0xFFE2E8F0),
                  textoColor: const Color(0xFF0B0F14),
                  alto: 54,
                  tamanoFuente: 24,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBoton({
    required String etiqueta,
    required VoidCallback onPressed,
    required Color fondo,
    required Color textoColor,
    Color? borde,
    double? alto,
    double tamanoFuente = 20,
    bool expandido = false,
  }) {
    final child = Center(
      child: Text(
        etiqueta,
        style: TextStyle(
          fontSize: tamanoFuente,
          fontWeight: FontWeight.w600,
          color: textoColor,
        ),
      ),
    );

    return SizedBox(
      height: expandido ? null : alto,
      width: double.infinity,
      child: Material(
        color: fondo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: borde ?? Colors.white.withValues(alpha: 0.08),
            width: borde != null ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: child,
        ),
      ),
    );
  }
}

class _TeclaConfig {
  final String etiqueta;
  final Color fondo;
  final Color textoColor;
  final Color? borde;
  final double tamanoFuente;
  final VoidCallback onTap;

  const _TeclaConfig({
    required this.etiqueta,
    required this.fondo,
    required this.textoColor,
    required this.onTap,
    this.borde,
    this.tamanoFuente = 20,
  });
}

class EvaluadorMatematico {
  static double evaluar(String expresion) {
    final normalizada = _normalizar(expresion);
    final tokens = _tokenizar(normalizada);
    if (tokens.isEmpty) {
      throw const FormatException('Expresión vacía');
    }
    final parser = _Parser(tokens);
    final resultado = parser.parseExpresion();
    if (!parser.esFin()) {
      throw const FormatException('Token inesperado');
    }
    return resultado;
  }

  static String _normalizar(String input) {
    return input
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('√', 'sqrt')
        .replaceAll('π', '(${math.pi})')
        .replaceAll(' ', '');
  }

  static List<String> _tokenizar(String expr) {
    final tokens = <String>[];
    final buffer = StringBuffer();

    for (var i = 0; i < expr.length; i++) {
      final ch = expr[i];
      if (_esDigitoOPunto(ch)) {
        buffer.write(ch);
      } else if (_esLetra(ch)) {
        if (buffer.isNotEmpty && _esNumero(buffer.toString())) {
          tokens.add(buffer.toString());
          tokens.add('*');
          buffer.clear();
        }
        buffer.write(ch);
      } else {
        if (buffer.isNotEmpty) {
          tokens.add(buffer.toString());
          buffer.clear();
        }
        if (ch == '(' &&
            tokens.isNotEmpty &&
            (_esNumero(tokens.last) ||
                tokens.last == ')' ||
                tokens.last == 'e')) {
          tokens.add('*');
        }
        if (tokens.isNotEmpty &&
            tokens.last == ')' &&
            (_esDigitoOPunto(ch) || _esLetra(ch) || ch == '(')) {
          tokens.add('*');
        }
        tokens.add(ch);
      }
    }

    if (buffer.isNotEmpty) {
      tokens.add(buffer.toString());
    }
    return tokens;
  }

  static bool _esDigitoOPunto(String ch) {
    return ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57 || ch == '.';
  }

  static bool _esLetra(String ch) {
    final code = ch.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }

  static bool _esNumero(String s) {
    return double.tryParse(s) != null;
  }
}

class _Parser {
  final List<String> _tokens;
  int _pos = 0;

  _Parser(this._tokens);

  bool esFin() => _pos >= _tokens.length;

  String? get _actual => esFin() ? null : _tokens[_pos];

  bool _consumir(String esperado) {
    if (_actual == esperado) {
      _pos++;
      return true;
    }
    return false;
  }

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

  double _parseTermino() {
    var valor = _parsePotencia();
    while (_actual == '*' || _actual == '/') {
      final op = _actual!;
      _pos++;
      final derecho = _parsePotencia();
      if (op == '/' && derecho == 0) {
        throw const FormatException('División entre cero');
      }
      valor = op == '*' ? valor * derecho : valor / derecho;
    }
    return valor;
  }

  double _parsePotencia() {
    var base = _parseUnario();
    if (_consumir('^')) {
      final exponente = _parsePotencia();
      base = math.pow(base, exponente).toDouble();
    }
    return base;
  }

  double _parseUnario() {
    if (_consumir('+')) {
      return _parseUnario();
    }
    if (_consumir('-')) {
      return -_parseUnario();
    }
    return _parsePrimario();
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

    if (token == 'e') {
      _pos++;
      return math.e;
    }

    if (_esFuncion(token)) {
      _pos++;
      if (!_consumir('(')) {
        throw const FormatException('Se esperaba "(" tras función');
      }
      final argumento = parseExpresion();
      if (!_consumir(')')) {
        throw const FormatException('Falta ")" en función');
      }
      return _aplicarFuncion(token, argumento);
    }

    final numero = double.tryParse(token);
    if (numero != null) {
      _pos++;
      return numero;
    }

    throw FormatException('Token inválido: $token');
  }

  bool _esFuncion(String token) {
    return token == 'sin' ||
        token == 'cos' ||
        token == 'tan' ||
        token == 'sqrt' ||
        token == 'log' ||
        token == 'ln';
  }

  double _aplicarFuncion(String fn, double x) {
    switch (fn) {
      case 'sin':
        return math.sin(x);
      case 'cos':
        return math.cos(x);
      case 'tan':
        return math.tan(x);
      case 'sqrt':
        if (x < 0) throw const FormatException('Raíz negativa');
        return math.sqrt(x);
      case 'log':
        if (x <= 0) throw const FormatException('Logaritmo no definido');
        return math.log(x) / math.ln10;
      case 'ln':
        if (x <= 0) throw const FormatException('Logaritmo natural no definido');
        return math.log(x);
      default:
        throw FormatException('Función desconocida: $fn');
    }
  }
}