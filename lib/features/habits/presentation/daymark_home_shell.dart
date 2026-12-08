import 'package:material_ui/material_ui.dart';

import '../domain/habit.dart';
import '../state/habit_view_model.dart';
import 'habit_detail_screen.dart';
import 'habit_form_sheet.dart';
import 'insights_screen.dart';
import 'routines_screen.dart';
import 'today_screen.dart';

class DaymarkHomeShell extends StatelessWidget {
  const DaymarkHomeShell({super.key, required this.viewModel});

  final HabitViewModel viewModel;

  Future<void> _showForm(BuildContext context, {Habit? habit}) async {
    final result = await showModalBottomSheet<HabitFormResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => HabitFormSheet(initialHabit: habit),
    );
    if (!context.mounted || result == null) return;

    if (habit == null) {
      await viewModel.addHabit(result.name, result.category);
    } else {
      await viewModel.updateHabit(
        habit.copyWith(name: result.name, category: result.category),
      );
    }
  }

  Future<bool> _confirmDelete(BuildContext context, Habit habit) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this habit?'),
        content: Text(
          '“${habit.name}” and its check-in history will be removed.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep habit'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return shouldDelete ?? false;
  }

  Future<void> _delete(
    BuildContext context,
    Habit habit, {
    bool popRoute = false,
  }) async {
    if (!await _confirmDelete(context, habit)) return;
    await viewModel.deleteHabit(habit.id);
    if (popRoute && context.mounted) Navigator.of(context).pop();
  }

  void _openDetails(BuildContext context, Habit habit) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => HabitDetailScreen(
          habitId: habit.id,
          viewModel: viewModel,
          onEdit: (current) => _showForm(context, habit: current),
          onDelete: (current) => _delete(context, current, popRoute: true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: viewModel,
    builder: (context, _) {
      final width = MediaQuery.sizeOf(context).width;
      final isWide = width >= 840;
      final pages = <Widget>[
        TodayScreen(
          viewModel: viewModel,
          onOpenHabit: (habit) => _openDetails(context, habit),
          onAdd: () => _showForm(context),
        ),
        RoutinesScreen(
          viewModel: viewModel,
          onAdd: () => _showForm(context),
          onEdit: (habit) => _showForm(context, habit: habit),
          onDelete: (habit) => _delete(context, habit),
          onOpenHabit: (habit) => _openDetails(context, habit),
        ),
        InsightsScreen(viewModel: viewModel),
      ];

      return Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.fact_check_outlined,
                  size: 19,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              const Text('Daymark'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: <Widget>[
              if (viewModel.errorMessage != null)
                MaterialBanner(
                  content: Text(viewModel.errorMessage!),
                  leading: const Icon(Icons.warning_amber_rounded),
                  actions: <Widget>[
                    TextButton(
                      onPressed: viewModel.dismissError,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              Expanded(
                child: isWide
                    ? Row(
                        children: <Widget>[
                          NavigationRail(
                            selectedIndex: viewModel.selectedTab,
                            labelType: NavigationRailLabelType.all,
                            onDestinationSelected: viewModel.selectTab,
                            destinations: _railDestinations,
                          ),
                          VerticalDivider(
                            width: 1,
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                          Expanded(
                            child: IndexedStack(
                              index: viewModel.selectedTab,
                              children: pages,
                            ),
                          ),
                        ],
                      )
                    : IndexedStack(
                        index: viewModel.selectedTab,
                        children: pages,
                      ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: isWide
            ? null
            : NavigationBar(
                selectedIndex: viewModel.selectedTab,
                onDestinationSelected: viewModel.selectTab,
                destinations: _bottomDestinations,
              ),
        floatingActionButton: viewModel.selectedTab == 0
            ? FloatingActionButton.extended(
                onPressed: () => _showForm(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add a habit'),
              )
            : null,
      );
    },
  );

  static const _bottomDestinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.today_outlined),
      selectedIcon: Icon(Icons.today),
      label: 'Today',
    ),
    NavigationDestination(
      icon: Icon(Icons.checklist_outlined),
      selectedIcon: Icon(Icons.checklist),
      label: 'Routines',
    ),
    NavigationDestination(
      icon: Icon(Icons.insights_outlined),
      selectedIcon: Icon(Icons.insights),
      label: 'Insights',
    ),
  ];

  static const _railDestinations = <NavigationRailDestination>[
    NavigationRailDestination(
      icon: Icon(Icons.today_outlined),
      selectedIcon: Icon(Icons.today),
      label: Text('Today'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.checklist_outlined),
      selectedIcon: Icon(Icons.checklist),
      label: Text('Routines'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.insights_outlined),
      selectedIcon: Icon(Icons.insights),
      label: Text('Insights'),
    ),
  ];
}
