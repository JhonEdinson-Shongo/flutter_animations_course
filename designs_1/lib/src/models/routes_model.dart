import 'package:flutter/material.dart';

final List<RouteItem> appRoutes = [
  RouteItem(title: 'Headers Custonpainter', icon: Icons.format_shapes_outlined, routeNamed: 'HeadersPage'),
  RouteItem(title: 'Animations', icon: Icons.animation_outlined, routeNamed: 'AnimationsPage'),
  RouteItem(title: 'Custom Progress', icon: Icons.refresh_rounded, routeNamed: 'CustomProgressPage'),
  RouteItem(title: 'SlideShow', icon: Icons.slideshow, routeNamed: 'SlideShowPage'),
  RouteItem(title: 'Pinterest Grid', icon: Icons.grid_view, routeNamed: 'PinterestGridPage'),
  RouteItem(title: 'Layout 1 ListView', icon: Icons.layers_outlined, routeNamed: 'Layout1Page'),
  RouteItem(title: 'Layout 2 Slivers', icon: Icons.splitscreen_rounded, routeNamed: 'Layout2Page'),
];

class RouteItem {
  final String title;
  final IconData icon;
  final String routeNamed;

  RouteItem({
    required this.title,
    required this.icon,
    required this.routeNamed,
  });
}