# Shongo - Portafolio de Diseños y Animaciones en Flutter

[![CI](https://github.com/JhonEdinson-Shongo/flutter_animations_course/actions/workflows/ci.yml/badge.svg)](https://github.com/JhonEdinson-Shongo/flutter_animations_course/actions/workflows/ci.yml)
[![Demo](https://img.shields.io/badge/Demo-GitHub%20Pages-222222?logo=github&logoColor=white)](https://jhonedinson-shongo.github.io/flutter_animations_course/)
![Flutter](https://img.shields.io/badge/Flutter-3.38-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![Provider](https://img.shields.io/badge/State%20Mgmt-Provider-7F52FF?logo=flutter&logoColor=white)
![Material Design](https://img.shields.io/badge/UI-Material%20Design-757575?logo=materialdesign&logoColor=white)
![Android](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/Platform-iOS-000000?logo=apple&logoColor=white)
![Web](https://img.shields.io/badge/Platform-Web-4285F4?logo=google-chrome&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

Espacio para encapsular ideas de estudio y diseños UI/UX en Flutter. El repositorio está organizado en subproyectos independientes: una plantilla base para arrancar diseños rápido y demos enfocadas en animaciones, `CustomPainter` y componentes reutilizables.

- Portafolio orientado a mostrar buenas prácticas y velocidad de prototipado.
- Subcarpetas autocontenidas para clonar, probar y extender sin fricción.

> **Demos en vivo** (se publican automáticamente con cada push a `main`):
> - `designs_1`: <https://jhonedinson-shongo.github.io/flutter_animations_course/>
> - `designs_2` (Travel / Destinos): <https://jhonedinson-shongo.github.io/flutter_animations_course/designs_2/>

## Enlaces Rápidos

- Ir a [`designs_1`](designs_1/README.md)
- Ir a [`designs_2`](designs_2/README.md) (Travel / Destinos)
- Plantilla base [`template_app`](template_app/)
- [Cómo ejecutar](#cómo-ejecutar)
- [Cómo crear un nuevo diseño](#crear-un-nuevo-diseño-desde-template_app)
- [Buenas prácticas](#buenas-prácticas)

## Estructura del Repositorio

- `designs_1/`: colección de pantallas y patrones visuales con animaciones, `CustomPainter`, slideshow, grid tipo Pinterest, etc. Documentación detallada en [designs_1/README.md](designs_1/README.md).
- `designs_2/`: mini app de viajes con splash animado, tab bar, carrusel 3D con parallax y clima en partículas, favoritos que vuelan, tablero de salidas split-flap, selector de asientos y boarding pass que se imprime. Documentación en [designs_2/README.md](designs_2/README.md).
- `template_app/`: plantilla lista para copiar y crear un nuevo diseño con estructura, rutas, tema y Provider configurados.
- `.github/workflows/`: CI (`flutter analyze` + `flutter test`) y despliegue de la demo en GitHub Pages.
- `.fvmrc`: versión de Flutter fijada para [FVM](https://fvm.app/).
- `LICENSE`: MIT.

## Proyectos

### designs_1

Demostraciones enfocadas en patrones de UI y animaciones:

- Animaciones controladas: `AnimationController`, `CurvedAnimation`, `AnimatedBuilder`.
- Transiciones de entrada con `animate_do` (p. ej. `FadeInLeft`).
- `CustomPainter` para headers curvos, ondas y gradientes.
- Slideshow configurable con indicadores, eje y posición personalizable.
- Grid estilo Pinterest usando `flutter_staggered_grid_view` más menú flotante.
- Estado compartido con `Provider`/`ChangeNotifier`.
- Drawer lateral en Home con encabezado (imagen + avatar) y switches para Dark/Custom Theme, con persistencia en `shared_preferences`.

Más info, snippets y rutas en [designs_1/README.md](designs_1/README.md).

### designs_2 — Travel / Destinos

Interfaz de una app de viajes, sin imágenes externas: paisajes y mapa dibujados con `CustomPainter`.

- Splash con estela dibujada por un avión y tab bar flotante con indicador animado.
- Carrusel con perspectiva 3D (`Matrix4`), parallax por capas y clima con partículas (gaviotas, pétalos, nieve, viento, arena).
- Corazón que vuela hasta la pestaña Favoritos y lista con `AnimatedList`.
- Tablero de salidas con letreros split-flap y selector de asientos.
- `Hero` con `flightShuttleBuilder` que interpola el radio de los bordes entre tarjeta y detalle.
- Entrada escalonada con `Interval` y tarjeta de datos que gira en 3D.
- Ruta que se dibuja con `PathMetric.extractPath` y un avión orientado con `getTangentForOffset`.
- Postales para lanzar con física y boarding pass que se "imprime" y vuelve al centro con `SpringSimulation`.
- Favoritos compartidos con `Provider`.

Más detalle en [designs_2/README.md](designs_2/README.md).

### template_app

Base mínima pero completa para acelerar nuevos diseños:

- App esqueleto con `MaterialApp`, `AppTheme`, `AppRoutes` y `Provider`.
- Estructura recomendada: `lib/` -> `models/`, `src/pages/`, `src/widgets/`, `src/router/`, `src/themes/`.
- Linting: `flutter_lints` activado (`analysis_options.yaml`).
- Localización por defecto: `en`, `es`.

Recomendado para iniciar un nuevo subproyecto clonado desde aquí.

## Requisitos

- Flutter 3.38 (versión fijada en `.fvmrc`; con FVM basta `fvm use`)
- Dart 3 (incluido con Flutter)
- Dispositivo/emulador Android o iOS, o Chrome para Web

## Cómo Ejecutar

Ejecuta cada subproyecto desde su carpeta:

```bash
# designs_1
cd designs_1
flutter pub get
flutter run

# designs_2
cd designs_2
flutter pub get
flutter run

# template_app (si quieres revisar la plantilla en ejecución)
cd template_app
flutter pub get
flutter run
```

Para validar antes de subir cambios (lo mismo que corre el CI):

```bash
flutter analyze
flutter test
```

## Crear un nuevo diseño desde template_app

1) Duplica la carpeta `template_app` y renómbrala (por ejemplo, `designs_3`).
2) Actualiza el `name` en `pubspec.yaml` y el `package` en imports si aplica.
3) Ajusta el `bundle id`/`applicationId` si vas a compilar en móvil.
4) Personaliza:
   - `lib/src/router/app_routes.dart` para nuevas rutas.
   - `lib/src/themes/app_theme.dart` para colores y tipografías.
   - `lib/models/` y `Provider` según el estado que requieras.
5) Agrega el nuevo proyecto a la `matrix` de `.github/workflows/ci.yml`.
6) Ejecuta `flutter pub get` y `flutter run` desde la carpeta del nuevo proyecto.

Sugerencia: mantén los assets dentro de cada subproyecto (`assets/`) para independencia total.

## Buenas Prácticas

- Estructura
  - `lib/models`: estado global con `ChangeNotifier`/`Provider`.
  - `lib/src/pages`: pantallas autocontenidas y enfocadas.
  - `lib/src/widgets`: componentes reutilizables, sin acoplar a páginas.
  - `lib/src/router`: rutas nombradas y `onGenerateRoute` de respaldo.
  - `lib/src/themes`: paleta, tipografías y estilos.
- Estado
  - Prefiere `Provider` por simplicidad. Eleva el estado solo cuando sea necesario.
  - Evita lógica de negocio en widgets; usa modelos o servicios.
- Estilo y Calidad
  - Lints activos (`flutter_lints`); corre `dart format .` antes de subir cambios.
  - Nombra archivos en `snake_case` y clases de forma descriptiva y consistente.
  - Mantén widgets pequeños, componibles y con una sola responsabilidad.
- Commits
  - Usa Conventional Commits: `feat:`, `fix:`, `refactor:`, `docs:`, `chore:`.
  - Mensajes cortos y claros; describe el "por qué" en el cuerpo si aplica.

## Roadmap

- ~~`designs_2`: trazos con `PathMetrics`, tarjeta 3D, física con resorte, animaciones escalonadas.~~ Hecho (Travel / Destinos).
- Clima del destino con partículas (lluvia, nieve, estrellas) y shaders (`FragmentProgram`).
- Map UI kit: radio animado (geofence visual) sobre el mapa de `designs_2`.
- GIFs de previsualización por demo en los README.

## Preguntas Frecuentes

- ¿Puedo ejecutar cada carpeta de forma independiente?
  - Sí. Cada subcarpeta es un proyecto Flutter autónomo.
- ¿Dónde agrego mis imágenes y SVGs?
  - Dentro de `assets/` de cada subproyecto, y decláralos en su `pubspec.yaml`.

## Licencia

Este repositorio se distribuye bajo licencia MIT. Ver [`LICENSE`](LICENSE) para más detalles.
