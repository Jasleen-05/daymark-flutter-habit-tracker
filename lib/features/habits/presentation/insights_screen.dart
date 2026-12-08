import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_labels.dart';
import '../state/habit_view_model.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.viewModel});

  final HabitViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final habits = viewModel.habits;
    final colors = Theme.of(context).colorScheme;
    final strongestHabit = habits.isEmpty
        ? null
        : habits.reduce(
            (first, second) =>
                first.streakThrough(viewModel.today) >=
                    second.streakThrough(viewModel.today)
                ? first
                : second,
          );

    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Your week',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateLabels.monthYear(viewModel.today),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  if (viewModel.isExampleData) ...<Widget>[
                    const SizedBox(height: 16),
                    Text(
                      'Sample week · example activity only',
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: colors.secondary),
                    ),
                  ],
                  const SizedBox(height: 28),
                  if (habits.isEmpty)
                    _EmptyInsights()
                  else ...<Widget>[
                    Text(
                      '${viewModel.completedThisWeek} of ${viewModel.expectedThisWeek} check-ins completed',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Counts include completed habits through today.',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: viewModel.weeklyCompletionRate,
                        minHeight: 8,
                        backgroundColor: colors.surfaceContainerHighest,
                        color: colors.primary,
                        semanticsLabel: 'Weekly habit completion rate',
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Daily check-ins',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ...viewModel.thisWeek.map((date) {
                      final count = viewModel.completionsOn(date);
                      final isFuture = date.isAfter(viewModel.today);
                      final fraction = habits.isEmpty
                          ? 0.0
                          : count / habits.length;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: 46,
                              child: Text(
                                DateLabels.weekdayShort(date),
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: isFuture
                                          ? colors.onSurfaceVariant
                                          : colors.onSurface,
                                    ),
                              ),
                            ),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: fraction,
                                  minHeight: 7,
                                  backgroundColor:
                                      colors.surfaceContainerHighest,
                                  color: isFuture
                                      ? colors.surfaceContainerHighest
                                      : colors.tertiary,
                                  semanticsLabel:
                                      '${DateLabels.weekday(date)} check-ins',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 42,
                              child: Text(
                                isFuture ? '—' : '$count/${habits.length}',
                                textAlign: TextAlign.end,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 28),
                    const Divider(),
                    const SizedBox(height: 18),
                    if (strongestHabit != null)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.local_fire_department_outlined,
                            color: colors.secondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              strongestHabit.streakThrough(viewModel.today) == 0
                                  ? 'A streak starts with one check-in.'
                                  : 'Longest current streak: ${strongestHabit.streakThrough(viewModel.today)} days on ${strongestHabit.name}.',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyInsights extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Your week starts here',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Add a routine, then your check-ins will appear here day by day.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
