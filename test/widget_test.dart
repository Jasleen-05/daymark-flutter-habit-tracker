import 'package:daymark/app/daymark_app.dart';
import 'package:daymark/features/habits/domain/habit.dart';
import 'package:daymark/features/habits/state/habit_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_habit_repository.dart';

void main() {
  testWidgets('marks a habit complete and opens the weekly recap', (
    tester,
  ) async {
    final today = DateTime(2026, 12, 9, 10);
    final repository = FakeHabitRepository();
    final viewModel = HabitViewModel(
      repository: repository,
      clock: () => today,
    );
    await viewModel.load();

    await tester.pumpWidget(DaymarkApp(viewModel: viewModel));
    await tester.pumpAndSettle();

    expect(find.text('Morning walk'), findsOneWidget);
    await tester.tap(find.byTooltip('Mark Morning walk complete'));
    await tester.pumpAndSettle();

    expect(viewModel.habits.first.isCompletedOn(today), isTrue);
    expect(
      find.text('Example data · edit or replace any routine'),
      findsNothing,
    );

    await tester.tap(find.text('Insights').first);
    await tester.pumpAndSettle();
    expect(find.text('Daily check-ins'), findsOneWidget);
  });

  testWidgets('adds a routine from the new-habit sheet', (tester) async {
    final viewModel = HabitViewModel(
      repository: FakeHabitRepository(savedHabits: <Habit>[]),
      clock: () => DateTime(2026, 12, 9, 10),
    );
    await viewModel.load();

    await tester.pumpWidget(DaymarkApp(viewModel: viewModel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a habit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Stretch after lunch');
    await tester.tap(find.text('Save habit'));
    await tester.pumpAndSettle();

    expect(
      viewModel.habits.any((habit) => habit.name == 'Stretch after lunch'),
      isTrue,
    );
  });
}
