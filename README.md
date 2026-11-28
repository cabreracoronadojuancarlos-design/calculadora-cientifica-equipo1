# Calculadora científica (Flutter)

Calculadora científica hecha en Flutter para la materia de **TOPICOS AVANZADOS DE PROGRAMACION**. Corre en el navegador y se publica sola en GitHub Pages cada vez que hacemos push a `main`.

Demo: https://cabreracoronadojuancarlos-design.github.io/calculadora-cientifica-equipo1/

![Deploy](https://github.com/cabreracoronadojuancarlos-design/calculadora-cientifica-equipo1/actions/workflows/deploy.yml/badge.svg)

 ![calculadora](docs/captura.png)

## Qué hace

- Suma, resta, multiplicación, división y potencia (`^`), con paréntesis y precedencia normal
- Multiplicación implícita: `2(3+4)`, `2π`, `3sin(30)`
- `sin`, `cos`, `tan`, `√`, `log` (base 10) y `ln` (natural)
- Constantes `π` y `e`
- Botón `ANS` para reutilizar el último resultado. Si después de `=` escribes un operador, sigue con ese resultado
- Botón `RAD/DEG` para cambiar entre radianes y grados (arranca en radianes)
- Si la expresión está mal escrita, divides entre cero o la función no está definida (`√(-4)`, `log(0)`, `tan(90)` en grados), sale `Error` en rojo

## Correrla en tu máquina

```bash
git clone https://github.com/cabreracoronadojuancarlos-design/calculadora-cientifica-equipo1.git

cd calculadora-cientifica-equipo1

flutter pub get

flutter run -d chrome
```

Para las pruebas: `flutter test`

## Cómo está organizado

- `lib/main.dart`: la interfaz y el estado de la calculadora
- `lib/evaluador.dart`: el evaluador de expresiones (tokenizador y parser), separado para poder probarlo solo
- `test/evaluador_test.dart`: pruebas de precedencia, multiplicación implícita, grados y errores
- `test/widget_test.dart`: pruebas de la pantalla (teclear y revisar el resultado)
- `.github/workflows/deploy.yml`: corre análisis y pruebas, y si todo pasa publica en Pages

## Pendiente

- No hay historial de operaciones
- No tiene factorial ni porcentaje
- No se puede usar con el teclado físico, solo con los botones
- Los resultados se redondean a 10 cifras significativas

## Referencias

- Documentación de Flutter: https://docs.flutter.dev
- Documentación de Dart: https://dart.dev/docs
- GitHub Actions y GitHub Pages: https://docs.github.com/en/actions
- 
## Licencia

MIT. Puedes usar, modificar y compartir el código libremente; ver el archivo `LICENSE`.

## Descargar

APK para Android en la sección [Releases](https://github.com/cabreracoronadojuancarlos-design/calculadora-cientifica-equipo1/releases).