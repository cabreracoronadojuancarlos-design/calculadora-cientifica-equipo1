# Calculadora Científica en Flutter

Aplicación de calculadora científica desarrollada en Dart y Flutter, con evaluación de expresiones matemáticas y despliegue web continuo en GitHub Pages.

**Demo en vivo:** https://cabreracoronadojuancarlos-design.github.io/calculadora-cientifica-equipo1/

## Características principales

Evalúa expresiones aritméticas respetando precedencia de operadores, agrupaciones con paréntesis y multiplicación implícita. Incluye funciones científicas como `sin`, `cos`, `tan`, `sqrt` y `log`, además de constantes como `pi` y `e`. Valida entradas mal formadas o indeterminaciones matemáticas y notifica el error en pantalla sin bloquear la aplicación.

## Estructura del proyecto

- `lib/main.dart`: interfaz gráfica, estado de la calculadora y motor de evaluación de expresiones.
- `test/widget_test.dart`: pruebas automatizadas para verificar renderizado y comportamiento básico.
- `.github/workflows/deploy.yml`: automatización de pruebas, compilación web (`flutter build web`) y publicación en GitHub Pages.
- `LICENSE`: licencia de uso del código fuente del repositorio.

## Requisitos previos

- Flutter SDK (canal `stable`) y Dart SDK instalados en el equipo.
- Navegador web (como Google Chrome o Microsoft Edge) para ejecutar la versión web.
- Git configurado para sincronizar cambios con GitHub.

## Ejecución local y pruebas

Clona el repositorio, instala dependencias, lanza la aplicación en el navegador y corre el conjunto de pruebas:

```bash
git clone [https://github.com/cabreracoronadojuancarlos-design/calculadora-cientifica-equipo1.git](https://github.com/cabreracoronadojuancarlos-design/calculadora-cientifica-equipo1.git)
cd calculadora-cientifica-equipo1
flutter pub get
flutter run -d chrome
flutter test