import 'package:material_ui/material_ui.dart';

import '../domain/habit.dart';

class HabitVisuals {
  const HabitVisuals._();

  static IconData iconFor(HabitCategory category) => switch (category) {
    HabitCategory.movement => Icons.directions_walk_rounded,
    HabitCategory.mindfulness => Icons.spa_rounded,
    HabitCategory.health => Icons.water_drop_rounded,
    HabitCategory.learning => Icons.menu_book_rounded,
  };

  static Color colorFor(HabitCategory category, ColorScheme scheme) =>
      switch (category) {
        HabitCategory.movement => scheme.tertiary,
        HabitCategory.mindfulness => scheme.primary,
        HabitCategory.health => scheme.secondary,
        HabitCategory.learning => Color.lerp(
          scheme.primary,
          scheme.tertiary,
          0.55,
        )!,
      };
}
