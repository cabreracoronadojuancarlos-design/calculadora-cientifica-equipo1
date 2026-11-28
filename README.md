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
- Git configurado para sincronizar   cambios con GitHub.
## Referencias (APA 7.ª ed.)

* Charnay, R., y Camous, F. (2012). *Aprender a resolver problemas*. Noveduc.
* Dart. (s. f.). *Dart language documentation*. Google. https://dart.dev/docs
* Dart. (s. f.). *Dart core library: `dart:math`*. Google. https://api.dart.dev/stable/dart-math/dart-math-library.html
* Flutter. (s. f.). *Flutter architectural overview*. Google. https://docs.flutter.dev/resources/architectural-overview
* Flutter. (s. f.). *Build and release a web app*. Google. https://docs.flutter.dev/deployment/web
* Flutter. (s. f.). *Testing Flutter apps*. Google. https://docs.flutter.dev/cookbook/testing
* Flutter. (s. f.). *Write your first Flutter app on the web*. Google. https://docs.flutter.dev/get-started/web
* Git. (s. f.). *Git reference documentation*. https://git-scm.com/docs
* GitHub. (s. f.). *About GitHub Actions*. GitHub Docs. https://docs.github.com/en/actions/about-github-actions/understanding-github-actions
* GitHub. (s. f.). *Configuring a publishing source for your GitHub Pages site*. GitHub Docs. https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site
* Knuth, D. E. (1997). *The art of computer programming: Fundamental algorithms* (3.ª ed., Vol. 1). Addison-Wesley.
* MDN Web Docs. (s. f.). *GitHub Pages*. Mozilla. https://developer.mozilla.org/
* Nielsen, J. (1994). *Usability engineering*. Morgan Kaufmann.
* Pressman, R. S., y Maxim, B. R. (2020). *Ingeniería del software: Un enfoque práctico* (9.ª ed.). McGraw-Hill.
* Sommerville, I. (2016). *Ingeniería de software* (10.ª ed.). Pearson.
## Ejecución local y pruebas

Clona el repositorio, instala dependencias, lanza la aplicación en el navegador y corre el conjunto de pruebas:

```bash
git clone [https://github.com/cabreracoronadojuancarlos-design/calculadora-cientifica-equipo1.git](https://github.com/cabreracoronadojuancarlos-design/calculadora-cientifica-equipo1.git)
cd calculadora-cientifica-equipo1
flutter pub get
flutter run -d chrome
flutter test