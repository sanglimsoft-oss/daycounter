import 'package:flutter/material.dart';

/// Icons an item can have. The names are stored, so do not rename them; the
/// native widgets do not draw them.
const itemIcons = <String, IconData>{
  'event': Icons.event_outlined,
  'star': Icons.star_outline,
  'heart': Icons.favorite_outline,
  'home': Icons.home_outlined,
  'clean': Icons.cleaning_services_outlined,
  'bed': Icons.bed_outlined,
  'water': Icons.water_drop_outlined,
  'plant': Icons.local_florist_outlined,
  'pet': Icons.pets_outlined,
  'car': Icons.directions_car_outlined,
  'fitness': Icons.fitness_center_outlined,
  'run': Icons.directions_run,
  'health': Icons.medical_services_outlined,
  'pill': Icons.medication_outlined,
  'haircut': Icons.content_cut,
  'book': Icons.menu_book_outlined,
  'work': Icons.work_outline,
  'travel': Icons.flight_outlined,
  'cake': Icons.cake_outlined,
  'tools': Icons.build_outlined,
};

IconData iconFor(String name) => itemIcons[name] ?? Icons.event_outlined;

/// Muted mid tones that read on both light and dark backgrounds.
const itemColors = <int>[
  0xFF5B7A8C,
  0xFF4A78A8,
  0xFF3F8A82,
  0xFF5E8A55,
  0xFFA07C30,
  0xFFB0604A,
  0xFFA85C74,
  0xFF7C6BA8,
];
