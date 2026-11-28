import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const MiCalculadoraApp());
}

class MiCalculadoraApp extends StatelessWidget {
  const MiCalculadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi calculadora, Equipo 1.',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF2B2F33),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1F2327),
          foregroundColor: Color(0xFFFFFFFF),
          elevation: 0,
        ),
      ),
      home: const PantallaCalculadora(),
    );
  }
}

class PantallaCalculadora extends StatefulWidget {
  const PantallaCalculadora({super.key});

  @override
  State<PantallaCalculadora> createState() => _PantallaCalculadoraState();
}

class _PantallaCalculadoraState extends State<PantallaCalculadora> {
  String textoPantalla = '0';
  String textoOperacion = '';
  bool esResultado = false;

  final List<List<String>> filasBotones = [
    ['sin', 'cos', 'tan', 'sqrt'],
    ['(', ')', 'x^y', 'log'],
    ['pi', 'e', 'C', 'DEL'],
    ['7', '8', '9', '/'],
    ['4', '5', '6', '*'],
    ['1', '2', '3', '-'],
    ['0', '.', '=', '+'],
  ];

  void presionarBoton(String valor) {
    setState(() {
      if (valor == 'C') {
        textoPantalla = '0';
        textoOperacion = '';
        esResultado = false;
        return;
      }

      if (valor == 'DEL') {
        if (textoPantalla == 'Error' || esResultado) {
          textoPantalla = '0';
          esResultado = false;
          return;
        }
        const List<String> funciones = ['sin(', 'cos(', 'tan(', 'sqrt(', 'log('];
        for (final String f in funciones) {
          if (textoPantalla.endsWith(f)) {
            textoPantalla =
                textoPantalla.substring(0, textoPantalla.length - f.length);
            if (textoPantalla.isEmpty) textoPantalla = '0';
            return;
          }
        }
        if (textoPantalla.length <= 1) {
          textoPantalla = '0';
        } else {
          textoPantalla = textoPantalla.substring(0, textoPantalla.length - 1);
        }
        return;
      }

      if (valor == '=') {
        if (textoPantalla == 'Error') return;
        try {
          String expresionOriginal = textoPantalla;
          final int abiertos = '('.allMatches(expresionOriginal).length;
          final int cerrados = ')'.allMatches(expresionOriginal).length;
          if (abiertos > cerrados) {
            expresionOriginal += ')' * (abiertos - cerrados);
          }

          final double resultado = evaluarExpresion(expresionOriginal);
          if (resultado.isNaN || resultado.isInfinite) {
            textoOperacion = '$expresionOriginal =';
            textoPantalla = 'Error';
          } else {
            textoOperacion = '$expresionOriginal =';
            textoPantalla = quitarCeros(resultado);
          }
          esResultado = true;
        } catch (e) {
          textoOperacion = '$textoPantalla =';
          textoPantalla = 'Error';
          esResultado = true;
        }
        return;
      }

      String textoInsertar = valor;
      if (valor == 'sin' ||
          valor == 'cos' ||
          valor == 'tan' ||
          valor == 'sqrt' ||
          valor == 'log') {
        textoInsertar = '$valor(';
      } else if (valor == 'x^y') {
        textoInsertar = '^';
      }

      final bool esOperador = (textoInsertar == '+' ||
          textoInsertar == '-' ||
          textoInsertar == '*' ||
          textoInsertar == '/' ||
          textoInsertar == '^');

      if (textoPantalla == 'Error') {
        textoPantalla = esOperador ? '0$textoInsertar' : textoInsertar;
        esResultado = false;
        return;
      }

      if (esResultado) {
        if (esOperador) {
          textoPantalla = '$textoPantalla$textoInsertar';
        } else {
          textoPantalla = (textoInsertar == '.') ? '0.' : textoInsertar;
        }
        esResultado = false;
        return;
      }

      if (textoPantalla == '0') {
        if (textoInsertar == '.') {
          textoPantalla = '0.';
        } else if (esOperador) {
          textoPantalla = '0$textoInsertar';
        } else {
          textoPantalla = textoInsertar;
        }
      } else {
        textoPantalla = '$textoPantalla$textoInsertar';
      }
    });
  }

  double evaluarExpresion(String expr) {
    expr = expr.replaceAll(' ', '');

    expr = expr.replaceAllMapped(
      RegExp(r'(\d|\)|pi|e)(\(|sin|cos|tan|sqrt|log|pi|e)'),
          (m) => '${m.group(1)}*${m.group(2)}',
    );

    expr = expr.replaceAll('pi', '(${math.pi})');
    expr = expr.replaceAllMapped(
      RegExp(r'(?<![a-zA-Z])e(?![a-zA-Z])'),
          (m) => '(${math.e})',
    );

    while (expr.contains('(')) {
      final int cierre = expr.indexOf(')');
      if (cierre == -1) throw Exception('Paréntesis sin cerrar');

      final int apertura = expr.lastIndexOf('(', cierre);
      if (apertura == -1) throw Exception('Paréntesis inválido');

      final String interior = expr.substring(apertura + 1, cierre);
      if (interior.isEmpty) throw Exception('Paréntesis vacío');

      final double valorInterior = evaluarOperacionesBasicas(interior);

      final String antes = expr.substring(0, apertura);
      String funcionEncontrada = '';
      for (final String f in ['sqrt', 'sin', 'cos', 'tan', 'log']) {
        if (antes.endsWith(f)) {
          funcionEncontrada = f;
          break;
        }
      }

      double resultadoBloque = valorInterior;
      int inicioReemplazo = apertura;

      if (funcionEncontrada.isNotEmpty) {
        inicioReemplazo = apertura - funcionEncontrada.length;
        final double radianes = valorInterior * math.pi / 180;
        if (funcionEncontrada == 'sin') {
          resultadoBloque = math.sin(radianes);
        } else if (funcionEncontrada == 'cos') {
          resultadoBloque = math.cos(radianes);
        } else if (funcionEncontrada == 'tan') {
          if (valorInterior % 180 == 90 || math.cos(radianes).abs() < 1e-12) {
            return double.nan;
          }
          resultadoBloque = math.tan(radianes);
        } else if (funcionEncontrada == 'sqrt') {
          if (valorInterior < 0) return double.nan;
          resultadoBloque = math.sqrt(valorInterior);
        } else if (funcionEncontrada == 'log') {
          if (valorInterior <= 0) return double.nan;
          resultadoBloque = math.log(valorInterior) / math.ln10;
        }
      }

      expr = expr.substring(0, inicioReemplazo) +
          resultadoBloque.toString() +
          expr.substring(cierre + 1);
    }

    if (expr.contains(')')) throw Exception('Paréntesis de cierre extra');

    return evaluarOperacionesBasicas(expr);
  }

  double evaluarOperacionesBasicas(String expr) {
    final List<String> tokens = [];
    String numeroActual = '';

    for (int i = 0; i < expr.length; i++) {
      final String c = expr[i];
      final bool esSignoNegativo = (c == '-') &&
          (i == 0 ||
              expr[i - 1] == '+' ||
              expr[i - 1] == '-' ||
              expr[i - 1] == '*' ||
              expr[i - 1] == '/' ||
              expr[i - 1] == '^');

      final bool esDigito = c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

      if (esDigito || c == '.' || esSignoNegativo) {
        if (c == '.' && numeroActual.contains('.')) {
          throw Exception('Punto decimal duplicado');
        }
        numeroActual += c;
      } else if (c == '+' || c == '-' || c == '*' || c == '/' || c == '^') {
        if (numeroActual.isEmpty || numeroActual == '-' || numeroActual == '.') {
          throw Exception('Operador inválido');
        }
        tokens.add(numeroActual);
        tokens.add(c);
        numeroActual = '';
      } else {
        throw Exception('Carácter no válido');
      }
    }

    if (numeroActual.isNotEmpty) {
      if (numeroActual == '-' || numeroActual == '.') {
        throw Exception('Número incompleto');
      }
      tokens.add(numeroActual);
    }
    if (tokens.isEmpty) return 0;

    for (int i = 1; i < tokens.length - 1; i += 2) {
      if (tokens[i] == '^') {
        final double a = double.parse(tokens[i - 1]);
        final double b = double.parse(tokens[i + 1]);
        final double res = math.pow(a, b).toDouble();
        tokens.replaceRange(i - 1, i + 2, [res.toString()]);
        i -= 2;
      }
    }

    for (int i = 1; i < tokens.length - 1; i += 2) {
      if (tokens[i] == '*' || tokens[i] == '/') {
        final double a = double.parse(tokens[i - 1]);
        final double b = double.parse(tokens[i + 1]);
        if (tokens[i] == '/' && b == 0) return double.nan;
        final double res = (tokens[i] == '*') ? (a * b) : (a / b);
        tokens.replaceRange(i - 1, i + 2, [res.toString()]);
        i -= 2;
      }
    }

    double total = double.parse(tokens[0]);
    for (int i = 1; i < tokens.length - 1; i += 2) {
      final String op = tokens[i];
      final double b = double.parse(tokens[i + 1]);
      if (op == '+') total += b;
      if (op == '-') total -= b;
    }

    return total;
  }

  String quitarCeros(double numero) {
    if (numero.abs() < 1e-12) {
      return '0';
    }
    if (numero % 1 == 0 && numero.abs() < 1e15) {
      return numero.toInt().toString();
    }
    String texto = numero.toStringAsFixed(6);
    while (texto.endsWith('0')) {
      texto = texto.substring(0, texto.length - 1);
    }
    if (texto.endsWith('.')) {
      texto = texto.substring(0, texto.length - 1);
    }
    return texto;
  }

  Color colorDeBoton(String valor) {
    if (valor == '=') {
      return const Color(0xFF4A5D23);
    }
    if (valor == 'C' ||
        valor == 'DEL' ||
        valor == '/' ||
        valor == '*' ||
        valor == '-' ||
        valor == '+' ||
        valor == 'x^y') {
      return const Color(0xFF556B2F);
    }
    if (valor == 'sin' ||
        valor == 'cos' ||
        valor == 'tan' ||
        valor == 'sqrt' ||
        valor == 'log' ||
        valor == 'pi' ||
        valor == 'e' ||
        valor == '(' ||
        valor == ')') {
      return const Color(0xFF5F7734);
    }
    return const Color(0xFF6B8E23);
  }

  double tamanoLetraBoton(String valor) {
    if (valor == 'DEL') return 17;
    if (valor.length >= 3) return 18;
    return 22;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi calculadora, Equipo 1.'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F2327),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF4A4F55), width: 1.2),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomRight,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            textoOperacion,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Color(0xFFD0D5DD),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            textoPantalla,
                            style: const TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: Column(
                      children: filasBotones.map((fila) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: fila.map((etiqueta) {
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: SizedBox(
                                      height: double.infinity,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: colorDeBoton(etiqueta),
                                          foregroundColor: const Color(0xFFFFFFFF),
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: () => presionarBoton(etiqueta),
                                        child: Text(
                                          etiqueta,
                                          softWrap: false,
                                          overflow: TextOverflow.fade,
                                          style: TextStyle(
                                            fontSize: tamanoLetraBoton(etiqueta),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}