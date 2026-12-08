import 'package:material_ui/material_ui.dart';

import '../domain/habit.dart';
import '../state/habit_view_model.dart';
import 'habit_list_row.dart';

class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({
    super.key,
    required this.viewModel,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenHabit,
  });

  final HabitViewModel viewModel;
  final VoidCallback onAdd;
  final ValueChanged<Habit> onEdit;
  final ValueChanged<Habit> onDelete;
  final ValueChanged<Habit> onOpenHabit;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final habits = viewModel.habits;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Routines',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Keep the habits you want to practice close at hand.',
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  if (viewModel.isExampleData) ...<Widget>[
                    const SizedBox(height: 20),
                    Text(
                      'These are example routines. Edit or remove them to make the list yours.',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton.tonalIcon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add routine'),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                ],
              ),
            ),
          ),
        ),
        if (habits.isEmpty)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Your routine list is clear. Add one small habit to begin.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ),
            ),
          )
        else
          ...habits.map((habit) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: <Widget>[
                      HabitListRow(
                        habit: habit,
                        streakDate: viewModel.today,
                        onTap: () => onOpenHabit(habit),
                        trailing: PopupMenuButton<String>(
                          tooltip: 'Actions for ${habit.name}',
                          onSelected: (action) {
                            if (action == 'edit') onEdit(habit);
                            if (action == 'delete') onDelete(habit);
                          },
                          itemBuilder: (context) =>
                              const <PopupMenuEntry<String>>[
                                PopupMenuItem<String>(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                        ),
                      ),
                      const Divider(),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
