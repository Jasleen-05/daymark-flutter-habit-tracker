import 'package:daymark/features/habits/domain/habit.dart';
import 'package:daymark/features/habits/state/habit_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_habit_repository.dart';

void main() {
  group('HabitViewModel', () {
    final today = DateTime(2026, 12, 9, 10);

    test('loads labeled examples when storage has no data yet', () async {
      final viewModel = HabitViewModel(
        repository: FakeHabitRepository(),
        clock: () => today,
      );

      await viewModel.load();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.isExampleData, isTrue);
      expect(viewModel.habits, hasLength(3));
    });

    test('saves a check-in and replaces example data with real data', () async {
      final repository = FakeHabitRepository();
      final viewModel = HabitViewModel(
        repository: repository,
        clock: () => today,
      );
      await viewModel.load();

      await viewModel.toggleCompletion('sample-walk');

      expect(viewModel.isExampleData, isFalse);
      expect(viewModel.habits.first.isCompletedOn(today), isTrue);
      expect(repository.saveCount, 1);
      expect(repository.savedHabits, hasLength(3));
    });

    test(
      'adds trimmed names and persists an empty starting collection',
      () async {
        final repository = FakeHabitRepository(savedHabits: <Habit>[]);
        final viewModel = HabitViewModel(
          repository: repository,
          clock: () => today,
        );
        await viewModel.load();

        await viewModel.addHabit('  Stretch  ', HabitCategory.movement);

        expect(viewModel.habits.single.name, 'Stretch');
        expect(repository.savedHabits?.single.name, 'Stretch');
      },
    );

    test(
      'rolls a change back and exposes an error when saving fails',
      () async {
        final repository = FakeHabitRepository(
          savedHabits: <Habit>[
            const Habit(
              id: 'walk',
              name: 'Walk',
              category: HabitCategory.movement,
            ),
          ],
        )..failOnSave = true;
        final viewModel = HabitViewModel(
          repository: repository,
          clock: () => today,
        );
        await viewModel.load();

        await viewModel.toggleCompletion('walk');

        expect(viewModel.habits.single.isCompletedOn(today), isFalse);
        expect(viewModel.errorMessage, contains('could not be saved'));
      },
    );

    test('does not allow selecting a future day', () async {
      final viewModel = HabitViewModel(
        repository: FakeHabitRepository(savedHabits: <Habit>[]),
        clock: () => today,
      );
      await viewModel.load();

      viewModel.selectDay(today.add(const Duration(days: 1)));

      expect(viewModel.selectedDay, DateTime(2026, 12, 9));
    });
  });
}
