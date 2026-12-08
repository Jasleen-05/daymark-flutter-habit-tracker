import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_labels.dart';
import '../domain/habit.dart';
import '../state/habit_view_model.dart';
import 'habit_list_row.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.viewModel,
    required this.onOpenHabit,
    required this.onAdd,
  });

  final HabitViewModel viewModel;
  final ValueChanged<Habit> onOpenHabit;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final habits = viewModel.habits;
    final colors = Theme.of(context).colorScheme;
    final count = viewModel.completedOnSelectedDay;
    final progress = habits.isEmpty ? 0.0 : count / habits.length;

    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: _centered(
            child: Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    viewModel.selectedDay == viewModel.today
                        ? 'Today'
                        : DateLabels.weekday(viewModel.selectedDay),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateLabels.dateHeading(viewModel.selectedDay),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  if (viewModel.isExampleData) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      'Example data · edit or replace any routine',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      Text(
                        'Your check-ins',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      Text(
                        habits.isEmpty
                            ? 'No habits yet'
                            : '$count of ${habits.length} done',
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (habits.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        minHeight: 7,
                        value: progress,
                        backgroundColor: colors.surfaceContainerHighest,
                        color: colors.primary,
                        semanticsLabel: 'Today’s completion progress',
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'This week',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _WeekStrip(viewModel: viewModel),
                  const SizedBox(height: 20),
                  const Divider(),
                ],
              ),
            ),
          ),
        ),
        if (habits.isEmpty)
          SliverToBoxAdapter(
            child: _centered(child: _EmptyHabits(onAdd: onAdd)),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final habit = habits[index];
                final isCompleted = habit.isCompletedOn(viewModel.selectedDay);
                return _centered(
                  child: Column(
                    children: <Widget>[
                      HabitListRow(
                        habit: habit,
                        completed: isCompleted,
                        streakDate: viewModel.selectedDay,
                        onTap: () => onOpenHabit(habit),
                        onToggle: () => viewModel.toggleCompletion(habit.id),
                      ),
                      const Divider(),
                    ],
                  ),
                );
              }, childCount: habits.length),
            ),
          ),
      ],
    );
  }

  Widget _centered({required Widget child}) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 820),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: child,
      ),
    ),
  );
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.viewModel});

  final HabitViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: viewModel.thisWeek.map((date) {
        final selected = date == viewModel.selectedDay;
        final future = date.isAfter(viewModel.today);
        final doneCount = viewModel.completionsOn(date);
        final hasCheckIn = doneCount > 0;
        return Expanded(
          child: Semantics(
            button: !future,
            selected: selected,
            label:
                '${DateLabels.weekday(date)}, ${DateLabels.monthShort(date)} ${date.day}, $doneCount check-ins',
            child: ExcludeSemantics(
              child: InkWell(
                onTap: future ? null : () => viewModel.selectDay(date),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: <Widget>[
                      Text(
                        DateLabels.weekdayShort(date),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: future
                              ? colors.onSurfaceVariant.withAlpha(130)
                              : colors.onSurfaceVariant,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected ? colors.primary : Colors.transparent,
                          border: date == viewModel.today && !selected
                              ? Border.all(color: colors.primary, width: 1.5)
                              : null,
                        ),
                        child: Text(
                          date.day.toString(),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: selected
                                    ? colors.onPrimary
                                    : colors.onSurface,
                                fontWeight: selected || hasCheckIn
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasCheckIn
                              ? (selected ? colors.primary : colors.tertiary)
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Start with one routine',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Choose something small enough to come back to tomorrow.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create your first habit'),
          ),
        ],
      ),
    );
  }
}
