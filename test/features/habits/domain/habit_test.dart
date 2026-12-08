import 'package:daymark/core/utils/date_labels.dart';
import 'package:daymark/features/habits/domain/habit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Habit', () {
    final today = DateTime(2026, 12, 9);

    test('toggles one date without changing other check-ins', () {
      final yesterday = today.subtract(const Duration(days: 1));
      final habit = Habit(
        id: 'read',
        name: 'Read a few pages',
        category: HabitCategory.learning,
        completedDates: <String>{DateLabels.key(yesterday)},
      );

      final checked = habit.toggleOn(today);
      final unchecked = checked.toggleOn(today);

      expect(checked.isCompletedOn(today), isTrue);
      expect(checked.isCompletedOn(yesterday), isTrue);
      expect(unchecked.isCompletedOn(today), isFalse);
      expect(unchecked.isCompletedOn(yesterday), isTrue);
    });

    test('counts a streak through the selected date', () {
      final habit = Habit(
        id: 'walk',
        name: 'Walk',
        category: HabitCategory.movement,
        completedDates: <String>{
          DateLabels.key(today),
          DateLabels.key(today.subtract(const Duration(days: 1))),
          DateLabels.key(today.subtract(const Duration(days: 2))),
        },
      );

      expect(habit.streakThrough(today), 3);
      expect(habit.streakThrough(today.add(const Duration(days: 1))), 3);
    });

    test('serializes into a JSON-compatible map and back', () {
      final original = Habit(
        id: 'water',
        name: 'Drink water',
        category: HabitCategory.health,
        completedDates: <String>{DateLabels.key(today)},
      );

      final restored = Habit.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.category, original.category);
      expect(restored.completedDates, original.completedDates);
    });
  });
}
