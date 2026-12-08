import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_labels.dart';
import '../domain/habit.dart';
import '../state/habit_view_model.dart';
import 'habit_visuals.dart';

class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({
    super.key,
    required this.habitId,
    required this.viewModel,
    required this.onEdit,
    required this.onDelete,
  });

  final String habitId;
  final HabitViewModel viewModel;
  final ValueChanged<Habit> onEdit;
  final ValueChanged<Habit> onDelete;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: viewModel,
    builder: (context, _) {
      Habit? habit;
      for (final item in viewModel.habits) {
        if (item.id == habitId) habit = item;
      }

      if (habit == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Habit details')),
          body: const Center(
            child: Text('This habit is no longer in your list.'),
          ),
        );
      }

      final currentHabit = habit;
      final colors = Theme.of(context).colorScheme;
      final accent = HabitVisuals.colorFor(currentHabit.category, colors);
      final streak = currentHabit.streakThrough(viewModel.today);
      final completedThisWeek = viewModel.thisWeek
          .where(currentHabit.isCompletedOn)
          .length;
      final elapsedDays = viewModel.thisWeek
          .where((date) => !date.isAfter(viewModel.today))
          .length;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Habit details'),
          actions: <Widget>[
            IconButton(
              tooltip: 'Edit ${currentHabit.name}',
              onPressed: () => onEdit(currentHabit),
              icon: const Icon(Icons.edit_outlined),
            ),
            PopupMenuButton<String>(
              tooltip: 'More options',
              onSelected: (action) {
                if (action == 'delete') onDelete(currentHabit);
              },
              itemBuilder: (context) => const <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Text('Delete habit'),
                ),
              ],
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
          children: <Widget>[
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: accent.withAlpha(30),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            HabitVisuals.iconFor(currentHabit.category),
                            color: accent,
                            size: 27,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                currentHabit.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currentHabit.category.label,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Divider(),
                    const SizedBox(height: 24),
                    Text(
                      'Current streak',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      streak == 0
                          ? 'Ready when you are'
                          : '$streak ${streak == 1 ? 'day' : 'days'}',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'This week',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$completedThisWeek of $elapsedDays check-ins completed',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: viewModel.thisWeek.map((date) {
                        final done = currentHabit.isCompletedOn(date);
                        final future = date.isAfter(viewModel.today);
                        return Expanded(
                          child: Column(
                            children: <Widget>[
                              Text(
                                DateLabels.weekdayShort(date),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: done
                                      ? colors.primary
                                      : colors.surfaceContainerHighest,
                                  border: future
                                      ? Border.all(color: colors.outlineVariant)
                                      : null,
                                ),
                                child: done
                                    ? Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                        color: colors.onPrimary,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Check-ins are saved on this device.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
