# designs_2 — Travel / Destinos

![Flutter](https://img.shields.io/badge/Flutter-3.38-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![Provider](https://img.shields.io/badge/State%20Mgmt-Provider-7F52FF?logo=flutter&logoColor=white)
![CustomPainter](https://img.shields.io/badge/Widget-CustomPainter-455A64)
![Android](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/Platform-iOS-000000?logo=apple&logoColor=white)
![Web](https://img.shields.io/badge/Platform-Web-4285F4?logo=google-chrome&logoColor=white)

Interfaz de una mini app de viajes, construida a partir de `template_app`. No usa imágenes externas: todos los paisajes y el mapa se dibujan con `CustomPainter`.

**Demo en vivo:** <https://jhonedinson-shongo.github.io/flutter_animations_course/designs_2/>

## Flujo de la app

**Splash** → **Tab bar** (Explorar · Favoritos · Salidas) → **Detalle** → **Ruta** / **Asientos** → **Boarding pass**

## Pantallas y técnicas

| Pantalla | Qué muestra | Técnicas |
|---|---|---|
| **Splash** (`SplashPage`) | Un avión dibuja una estela punteada con un rizo y el logo entra letra por letra. Tocar la salta. | `PathMetric.extractPath`, `getTangentForOffset`, `Interval` por letra |
| **Tab bar** (`HomeShell`) | Barra flotante con indicador que se desliza con rebote; la etiqueta solo aparece en la pestaña activa. | `AnimatedPositioned` + `Curves.easeOutBack`, `AnimatedSize`, `IndexedStack` con `TickerMode` y `HeroMode` |
| **Explorar** (`ExplorePage`) | Carrusel 3D con parallax por capas y clima animado en cada paisaje. Al dar like, el corazón **vuela hasta la pestaña Favoritos**. | `Matrix4`, parallax en `CustomPainter`, `OverlayEntry` + curva de Bézier, `TweenSequence` |
| **Favoritos** (`FavoritesPage`) | Lista que anima altas y bajas, con estado vacío. | `AnimatedList` sincronizada con un `ChangeNotifier`, `SizeTransition` |
| **Salidas** (`DeparturesPage`) | Tablero de aeropuerto con letreros **split-flap**: las paletas giran hasta formar hora, destino y estado; los estados cambian solos y el reloj es real. | Paleta partida en dos mitades con `ClipRect` + `rotateX`, cascada con retardos |
| **Detalle** (`DestinationPage`) | Hero desde la tarjeta, texto escalonado, tarjeta que gira y una pila de **postales** para lanzar a los lados. | `flightShuttleBuilder`, `Interval`, flip 3D, swipe deck con `SpringSimulation` |
| **Ruta** (`RoutePage`) | La ruta se dibuja y un avión la sigue; al final "aterriza" para no tapar el destino. | `PathMetric`, curvas cuadráticas, `Slider` para recorrer la animación |
| **Asientos** (`SeatsPage`) | Cabina del avión con asientos libres/ocupados; al elegir uno sube un panel para confirmar. | `AnimatedScale`, `AnimatedContainer`, `AnimatedSwitcher` con slide |
| **Boarding pass** (`BoardingPassPage`) | El pase se **imprime** saliendo de una ranura; luego se arrastra, se inclina y vuelve con resorte. | `ClipRect` + traslación, `CustomClipper` + `Path.combine`, `SpringSimulation` |

### Clima por destino

Cada paisaje tiene una capa de partículas (`WeatherLayer`), calculadas como función del tiempo y repintadas con un `Ticker` sin reconstruir widgets. Se detiene si el sistema tiene activado "reducir movimiento".

| Destino | Partículas |
|---|---|
| Cartagena | Gaviotas aleteando |
| Kioto | Pétalos de cerezo que giran |
| Reikiavik | Nieve y estrellas fugaces |
| Patagonia | Ráfagas de viento |
| Merzouga | Arena en movimiento |

## Estructura

```
lib/
├── main.dart
├── models/
│   ├── destination.dart        # datos de los destinos (ilustrativos)
│   └── favorites_model.dart    # ChangeNotifier de favoritos
└── src/
    ├── pages/                  # splash, home_shell, explore, favorites, departures,
    │                           # destination, route, seats, boarding_pass
    ├── router/app_routes.dart  # onGenerateRoute con argumentos tipados
    ├── themes/app_theme.dart
    └── widgets/
        ├── landscape_painter.dart   # paisaje por capas con parallax
        ├── weather.dart             # partículas de clima
        ├── destination_art.dart     # ilustración + clima + shuttle del Hero
        ├── animated_tab_bar.dart    # barra inferior flotante
        ├── heart_flight.dart        # corazón que vuela a Favoritos
        ├── split_flap.dart          # letreros de tablero de aeropuerto
        ├── postcard_deck.dart       # pila de postales deslizable
        ├── flip_card.dart
        ├── staggered_entrance.dart
        ├── route_map.dart           # RouteGeometry + RouteMapPainter
        ├── ticket.dart              # TicketClipper, línea punteada, código de barras
        └── round_buttons.dart       # botón circular y favorito
```

## Cómo ejecutarlo

```bash
cd designs_2
flutter pub get
flutter run
```

Tests de humo (splash, favoritos que vuelan y lista animada, tablero de salidas y flujo detalle → postales → ruta → asientos → boarding pass):

```bash
flutter test
```

> Los datos de clima, tiempos de vuelo y el mapa son ilustrativos: el mapa no es geográfico.
