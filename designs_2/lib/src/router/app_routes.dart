import 'package:designs_2/models/destination.dart';
import 'package:designs_2/src/pages/pages.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static const initialRoute = SplashPage.routeName;

  static Map<String, WidgetBuilder> getAppRoutes() {
    return {
      SplashPage.routeName: (context) => const SplashPage(),
    };
  }

  /// Rutas con transición propia o que reciben argumentos.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case HomeShell.routeName:
        return _fadeRoute(settings, const HomeShell(), duration: 600);
      case DestinationPage.routeName when args is Destination:
        return _fadeRoute(settings, DestinationPage(destination: args));
      case RoutePage.routeName when args is Destination:
        return _material(settings, RoutePage(destination: args));
      case SeatsPage.routeName when args is Destination:
        return _material(settings, SeatsPage(destination: args));
      case BoardingPassPage.routeName when args is BoardingPassArgs:
        return _material(
          settings,
          BoardingPassPage(
              destination: args.destination,
              seat: args.seat,
              printIn: args.printIn),
        );
    }
    return MaterialPageRoute(builder: (context) => const AlertPage());
  }

  static Route<dynamic> _material(RouteSettings settings, Widget page) =>
      MaterialPageRoute(settings: settings, builder: (context) => page);

  /// Transición con fundido para que el protagonista sea el vuelo del Hero.
  static Route<dynamic> _fadeRoute(RouteSettings settings, Widget page,
      {int duration = 650}) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: Duration(milliseconds: duration),
      reverseTransitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }
}
