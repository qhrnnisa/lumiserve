import 'package:flutter/material.dart';

/// An icon the user can pick for a service.
class ServiceIconOption {
  const ServiceIconOption(this.key, this.label, this.icon);

  final String key;
  final String label;
  final IconData icon;
}

/// Icons are stored in Firestore as a short text key (e.g. "design"),
/// not as a raw code point, so release builds can tree-shake icon fonts.
class ServiceIcons {
  ServiceIcons._();

  static const String fallbackKey = 'support';

  static const List<ServiceIconOption> options = [
    ServiceIconOption('design', 'Design', Icons.brush_rounded),
    ServiceIconOption('code', 'Development', Icons.code_rounded),
    ServiceIconOption('camera', 'Photography', Icons.photo_camera_rounded),
    ServiceIconOption('spa', 'Beauty & Spa', Icons.spa_rounded),
    ServiceIconOption('cleaning', 'Cleaning', Icons.cleaning_services_rounded),
    ServiceIconOption('delivery', 'Delivery', Icons.local_shipping_rounded),
    ServiceIconOption('tutor', 'Tutoring', Icons.school_rounded),
    ServiceIconOption('repair', 'Repair', Icons.build_rounded),
    ServiceIconOption('health', 'Health', Icons.favorite_rounded),
    ServiceIconOption('food', 'Food & Catering', Icons.restaurant_rounded),
    ServiceIconOption('fitness', 'Fitness', Icons.fitness_center_rounded),
    ServiceIconOption('music', 'Music', Icons.music_note_rounded),
    ServiceIconOption('event', 'Events', Icons.celebration_rounded),
    ServiceIconOption('travel', 'Travel', Icons.flight_takeoff_rounded),
    ServiceIconOption('pets', 'Pet Care', Icons.pets_rounded),
    ServiceIconOption('support', 'Support', Icons.support_agent_rounded),
  ];

  static IconData iconFor(String key) {
    for (final option in options) {
      if (option.key == key) return option.icon;
    }
    return Icons.support_agent_rounded;
  }

  static bool isValidKey(String? key) =>
      options.any((option) => option.key == key);
}

/// Accent colours a service card can use.
class ServicePalette {
  ServicePalette._();

  static const List<Color> colors = [
    Color(0xFF5B3FD9), // violet
    Color(0xFFFF7A59), // coral
    Color(0xFF16A394), // teal
    Color(0xFFE0457B), // rose
    Color(0xFF2F80ED), // blue
    Color(0xFFF2A93B), // amber
  ];
}
