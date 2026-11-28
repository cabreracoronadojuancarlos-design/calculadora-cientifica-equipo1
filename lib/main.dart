import 'package:flutter/material.dart';

import 'evaluador.dart';

void main() => runApp(const CalculadoraCientificaApp());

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

enum _Tipo { numero, operador, funcion, accion, igual }

class _Estilo {
  const _Estilo(this.fondo, this.texto, [this.borde]);
  final Color fondo;
  final Color texto;
  final Color? borde;
}

const _estilos = {
  _Tipo.numero: _Estilo(Color(0xFF222C3B), Color(0xFFF1F5F9)),
  _Tipo.operador: _Estilo(Color(0xFF2B384B), Color(0xFFE2E8F0)),
  _Tipo.funcion: _Estilo(Color(0xFF18202C), Color(0xFFB8C4D4)),
  _Tipo.accion: _Estilo(
    Color(0xFF334155),
    Color(0xFFF8FAFC),
    Color(0xFF64748B),
  ),
  _Tipo.igual: _Estilo(
    Color(0xFF94A3B8),
    Color(0xFF0B0F14),
    Color(0xFFE2E8F0),
  ),
};

class _Tecla {
  const _Tecla(
      this.texto,
      this.tipo,
      this.onTap, {
        this.flex = 1,
        this.fuente = 20,
      });

  final String texto;
  final _Tipo tipo;
  final VoidCallback onTap;
  final int flex;
  final double fuente;
}

class CalculadoraScreen extends StatefulWidget {
  const CalculadoraScreen({super.key});

  @override
  State<CalculadoraScreen> createState() => _CalculadoraScreenState();
}

class _CalculadoraScreenState extends State<CalculadoraScreen> {
  String _expresion = '';
  String _resultado = '0';
  double? _ultimo;
  bool _esError = false;
  bool _recienCalculado = false;
  bool _grados = false;

  // lo que DEL borra completo en vez de un caracter
  static const _bloques = ['sin(', 'cos(', 'tan(', 'log(', 'ln(', '√(', 'ans'];

  void _agregar(String token) {
    setState(() {
      if (_esError) {
        _expresion = '';
        _resultado = '0';
        _esError = false;
      } else if (_recienCalculado) {
        // si sigue un operador se continúa con el resultado, si no se empieza de cero
        _expresion = '+-×÷^'.contains(token) ? 'ans' : '';
      }
      _recienCalculado = false;
      _expresion += token;
    });
  }

  void _limpiar() {
    setState(() {
      _expresion = '';
      _resultado = '0';
      _esError = false;
      _recienCalculado = false;
    });
  }

  void _borrar() {
    if (_esError) {
      _limpiar();
      return;
    }
    setState(() {
      _recienCalculado = false;
      for (final b in _bloques) {
        if (_expresion.endsWith(b)) {
          _expresion = _expresion.substring(0, _expresion.length - b.length);
          return;
        }
      }
      if (_expresion.isNotEmpty) {
        _expresion = _expresion.substring(0, _expresion.length - 1);
      }
    });
  }

  void _insertarAns() {
    if (_ultimo != null) _agregar('ans');
  }

  void _evaluar() {
    if (_expresion.trim().isEmpty) return;
    try {
      final valor = EvaluadorMatematico.evaluar(
        _expresion,
        grados: _grados,
        ans: _ultimo ?? 0,
      );
      final texto = _formatear(valor);
      setState(() {
        _resultado = texto;
        _ultimo = double.parse(texto);
        _esError = false;
        _recienCalculado = true;
      });
    } on FormatException {
      setState(() {
        _resultado = 'Error';
        _esError = true;
        _recienCalculado = false;
      });
    }
  }

  String _formatear(double v) {
    if (v.isNaN || v.isInfinite) {
      throw const FormatException('Resultado no válido');
    }
    if (v.abs() < 1e-12) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-11 && v.abs() < 1e15) {
      return v.round().toString();
    }
    return double.parse(v.toStringAsPrecision(10)).toString();
  }

  _Tecla _num(String t) => _Tecla(t, _Tipo.numero, () => _agregar(t));

  _Tecla _op(String t) => _Tecla(t, _Tipo.operador, () => _agregar(t));

  _Tecla _fn(String etiqueta, [String? token]) => _Tecla(
    etiqueta,
    _Tipo.funcion,
        () => _agregar(token ?? etiqueta),
    fuente: 15,
  );

  @override
  Widget build(BuildContext context) {
    final cientificas = [
      [_fn('sin', 'sin('), _fn('cos', 'cos('), _fn('tan', 'tan('), _fn('√', '√(')],
      [_fn('log', 'log('), _fn('ln', 'ln('), _fn('π'), _fn('e')],
    ];

    final teclado = [
      [
        _Tecla('C', _Tipo.accion, _limpiar),
        _Tecla('DEL', _Tipo.accion, _borrar),
        _fn('('),
        _fn(')'),
      ],
      [_num('7'), _num('8'), _num('9'), _op('÷')],
      [_num('4'), _num('5'), _num('6'), _op('×')],
      [_num('1'), _num('2'), _num('3'), _op('-')],
      [
        _Tecla('ANS', _Tipo.funcion, _insertarAns, fuente: 15),
        _num('0'),
        _num('.'),
        _op('+'),
      ],
    ];

    final ultima = [
      _Tecla(
        _grados ? 'DEG' : 'RAD',
        _Tipo.accion,
            () => setState(() => _grados = !_grados),
        fuente: 16,
      ),
      _op('^'),
      _Tecla('=', _Tipo.igual, _evaluar, flex: 2, fuente: 24),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _pantalla(),
                  const SizedBox(height: 12),
                  for (final f in cientificas)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _fila(f, 42),
                    ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Column(
                      children: [
                        for (final f in teclado)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: _fila(f, null),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _fila(ultima, 54),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pantalla() {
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
                color: _esError ? Colors.redAccent : const Color(0xFFF8FAFC),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fila(List<_Tecla> teclas, double? alto) {
    return Row(
      children: [
        for (final t in teclas)
          Expanded(flex: t.flex, child: _boton(t, alto)),
      ],
    );
  }

  Widget _boton(_Tecla t, double? alto) {
    final e = _estilos[t.tipo]!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: alto,
        child: Material(
          color: e.fondo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: e.borde ?? Colors.white.withValues(alpha: 0.08),
              width: e.borde != null ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: t.onTap,
            child: Center(
              child: Text(
                t.texto,
                style: TextStyle(
                  fontSize: t.fuente,
                  fontWeight: FontWeight.w600,
                  color: e.texto,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
