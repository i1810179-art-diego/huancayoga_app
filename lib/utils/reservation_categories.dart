Map<String, String> parseReservationCategories(Object? value) {
  final categories = <String, String>{};

  if (value is Map) {
    for (final entry in value.entries) {
      final key = entry.key;
      final label = entry.value;
      if (key is! String || label is! String || key.isEmpty || label.isEmpty) {
        throw const FormatException('Categorías de reserva no válidas.');
      }
      categories[key] = label;
    }
  } else if (value is List) {
    for (final label in value) {
      if (label is! String || label.isEmpty) {
        throw const FormatException('Categorías de reserva no válidas.');
      }
      categories[label] = label;
    }
  } else {
    throw const FormatException('Categorías de reserva no válidas.');
  }

  if (categories.isEmpty) {
    throw const FormatException('No hay categorías de reserva disponibles.');
  }
  return categories;
}
