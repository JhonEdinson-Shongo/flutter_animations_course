import 'package:flutter/material.dart';

/// Tipo de paisaje que dibuja `LandscapePainter`.
enum LandscapeKind { coast, hills, aurora, peaks, dunes }

/// Partículas animadas sobre el paisaje (`WeatherLayer`).
enum WeatherKind { birds, petals, snow, wind, sand }

class RouteStop {
  const RouteStop(this.name, this.code, this.point);

  final String name;

  /// Código IATA del aeropuerto o ciudad.
  final String code;

  /// Posición normalizada (0..1) sobre el mapa ilustrado. No es geográfica.
  final Offset point;
}

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.country,
    required this.tagline,
    required this.description,
    required this.temperature,
    required this.flightTime,
    required this.bestSeason,
    required this.departure,
    required this.gate,
    required this.kind,
    required this.weather,
    required this.sky,
    required this.sun,
    required this.far,
    required this.near,
    required this.accent,
    required this.stops,
    required this.postcards,
  });

  final String id;
  final String name;
  final String country;
  final String tagline;
  final String description;
  final String temperature;
  final String flightTime;
  final String bestSeason;

  /// Hora de salida y puerta (tablero de salidas y boarding pass).
  final String departure;
  final String gate;

  final LandscapeKind kind;
  final WeatherKind weather;

  /// Degradado del cielo: [arriba, abajo].
  final List<Color> sky;
  final Color sun;
  final Color far;
  final Color near;
  final Color accent;

  /// Itinerario desde el origen (primer elemento) hasta el destino (último).
  final List<RouteStop> stops;

  /// Títulos de las postales del detalle.
  final List<String> postcards;

  RouteStop get origin => stops.first;
  RouteStop get arrival => stops.last;

  /// Número de vuelo ficticio, estable para cada destino.
  String get flightNumber =>
      'SA ${100 + id.codeUnits.fold(0, (a, b) => a + b) * 7 % 900}';

  /// Semilla estable para generar detalles pseudoaleatorios (asientos, barras).
  int get seed => id.codeUnits.fold(17, (a, b) => (a * 31 + b) & 0x7fffffff);
}

/// Datos ilustrativos para la demo (clima y tiempos de vuelo aproximados).
const List<Destination> destinations = [
  Destination(
    id: 'cartagena',
    name: 'Cartagena',
    country: 'Colombia',
    tagline: 'Murallas, mar Caribe y atardeceres naranja.',
    description:
        'Camina la ciudad amurallada al caer la tarde, cruza a las Islas del '
        'Rosario y termina el día viendo el sol hundirse en el Caribe.',
    temperature: '30 °C',
    flightTime: '~1 h 30 m',
    bestSeason: 'Dic – Abr',
    departure: '06:40',
    gate: 'A3',
    kind: LandscapeKind.coast,
    weather: WeatherKind.birds,
    sky: [Color(0xFFFF9A62), Color(0xFFFFD6A5)],
    sun: Color(0xFFFFF3D6),
    far: Color(0xFFE07A5F),
    near: Color(0xFF3D5A80),
    accent: Color(0xFFFF7A59),
    stops: [
      RouteStop('Bogotá', 'BOG', Offset(0.32, 0.72)),
      RouteStop('Medellín', 'MDE', Offset(0.18, 0.46)),
      RouteStop('Cartagena', 'CTG', Offset(0.42, 0.18)),
    ],
    postcards: [
      'La ciudad amurallada',
      'Islas del Rosario',
      'Atardecer frente al mar',
      'Calles de Getsemaní',
    ],
  ),
  Destination(
    id: 'kyoto',
    name: 'Kioto',
    country: 'Japón',
    tagline: 'Templos, bambú y cerezos en flor.',
    description:
        'Recorre los miles de toriis de Fushimi Inari, piérdete en el bosque '
        'de bambú de Arashiyama y cena kaiseki en Gion.',
    temperature: '16 °C',
    flightTime: '~22 h',
    bestSeason: 'Mar – May',
    departure: '09:15',
    gate: 'C7',
    kind: LandscapeKind.hills,
    weather: WeatherKind.petals,
    sky: [Color(0xFFF8B7C8), Color(0xFFFDE2E4)],
    sun: Color(0xFFFFFFFF),
    far: Color(0xFFB5838D),
    near: Color(0xFF6D597A),
    accent: Color(0xFFE5989B),
    stops: [
      RouteStop('Bogotá', 'BOG', Offset(0.12, 0.74)),
      RouteStop('Los Ángeles', 'LAX', Offset(0.32, 0.38)),
      RouteStop('Tokio', 'HND', Offset(0.70, 0.24)),
      RouteStop('Kioto', 'UKY', Offset(0.84, 0.58)),
    ],
    postcards: [
      'Fushimi Inari',
      'Bosque de Arashiyama',
      'Templo Kinkaku-ji',
      'Cerezos en Gion',
    ],
  ),
  Destination(
    id: 'reykjavik',
    name: 'Reikiavik',
    country: 'Islandia',
    tagline: 'Auroras boreales sobre montañas nevadas.',
    description:
        'Persigue la aurora en noches despejadas, relájate en aguas termales '
        'y recorre el Círculo Dorado entre géiseres y cascadas.',
    temperature: '-1 °C',
    flightTime: '~14 h',
    bestSeason: 'Sep – Mar',
    departure: '11:30',
    gate: 'B12',
    kind: LandscapeKind.aurora,
    weather: WeatherKind.snow,
    sky: [Color(0xFF0B132B), Color(0xFF1C2541)],
    sun: Color(0xFFE0E1DD),
    far: Color(0xFF3A506B),
    near: Color(0xFFDDE6EF),
    accent: Color(0xFF5BC0BE),
    stops: [
      RouteStop('Bogotá', 'BOG', Offset(0.18, 0.80)),
      RouteStop('Nueva York', 'JFK', Offset(0.34, 0.44)),
      RouteStop('Reikiavik', 'KEF', Offset(0.66, 0.16)),
    ],
    postcards: [
      'Aurora sobre la bahía',
      'Laguna Azul',
      'Géiser Strokkur',
      'Cascada Gullfoss',
    ],
  ),
  Destination(
    id: 'patagonia',
    name: 'Patagonia',
    country: 'Argentina',
    tagline: 'Picos de granito, glaciares y viento del sur.',
    description:
        'Sube al mirador del Fitz Roy al amanecer, camina sobre el glaciar '
        'Perito Moreno y duerme bajo un cielo lleno de estrellas.',
    temperature: '8 °C',
    flightTime: '~9 h',
    bestSeason: 'Nov – Mar',
    departure: '14:05',
    gate: 'A9',
    kind: LandscapeKind.peaks,
    weather: WeatherKind.wind,
    sky: [Color(0xFF8ECAE6), Color(0xFFDCEFF6)],
    sun: Color(0xFFFFFFFF),
    far: Color(0xFF8DA9C4),
    near: Color(0xFF355070),
    accent: Color(0xFF219EBC),
    stops: [
      RouteStop('Bogotá', 'BOG', Offset(0.40, 0.14)),
      RouteStop('Buenos Aires', 'EZE', Offset(0.66, 0.54)),
      RouteStop('El Calafate', 'FTE', Offset(0.36, 0.84)),
    ],
    postcards: [
      'Amanecer en el Fitz Roy',
      'Glaciar Perito Moreno',
      'Laguna de los Tres',
      'Ruta 40',
    ],
  ),
  Destination(
    id: 'merzouga',
    name: 'Merzouga',
    country: 'Marruecos',
    tagline: 'Dunas doradas y noches bajo las estrellas.',
    description:
        'Llega en camello a un campamento entre las dunas de Erg Chebbi, '
        'mira el amanecer desde la cima y explora la medina de Marrakech.',
    temperature: '28 °C',
    flightTime: '~16 h',
    bestSeason: 'Oct – Abr',
    departure: '18:50',
    gate: 'D2',
    kind: LandscapeKind.dunes,
    weather: WeatherKind.sand,
    sky: [Color(0xFFFFB347), Color(0xFFFFE5B4)],
    sun: Color(0xFFFFF8E7),
    far: Color(0xFFE9A46A),
    near: Color(0xFFC46A2F),
    accent: Color(0xFFE76F51),
    stops: [
      RouteStop('Bogotá', 'BOG', Offset(0.12, 0.66)),
      RouteStop('Madrid', 'MAD', Offset(0.50, 0.26)),
      RouteStop('Marrakech', 'RAK', Offset(0.66, 0.58)),
      RouteStop('Errachidia', 'ERH', Offset(0.86, 0.40)),
    ],
    postcards: [
      'Dunas de Erg Chebbi',
      'Campamento bereber',
      'Medina de Marrakech',
      'Amanecer en camello',
    ],
  ),
];
