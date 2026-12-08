import 'package:material_ui/material_ui.dart';

import '../domain/habit.dart';
import 'habit_visuals.dart';

class HabitListRow extends StatelessWidget {
  const HabitListRow({
    super.key,
    required this.habit,
    required this.onTap,
    this.completed,
    this.onToggle,
    this.trailing,
    this.streakDate,
  });

  final Habit habit;
  final VoidCallback onTap;
  final bool? completed;
  final VoidCallback? onToggle;
  final Widget? trailing;
  final DateTime? streakDate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = HabitVisuals.colorFor(habit.category, colors);
    final streak = habit.streakThrough(streakDate ?? DateTime.now());

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withAlpha(28),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  HabitVisuals.iconFor(habit.category),
                  color: accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: completed == true
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      streak > 0
                          ? '${habit.category.label} · $streak day streak'
                          : habit.category.label,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (onToggle != null) ...<Widget>[
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: completed == true
                      ? 'Mark ${habit.name} incomplete'
                      : 'Mark ${habit.name} complete',
                  onPressed: onToggle,
                  icon: Icon(
                    completed == true ? Icons.check_rounded : Icons.add_rounded,
                  ),
                ),
              ],
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
