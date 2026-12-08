import 'package:material_ui/material_ui.dart';

import '../features/habits/presentation/daymark_home_shell.dart';
import '../features/habits/state/habit_view_model.dart';
import '../core/theme/daymark_theme.dart';

class DaymarkApp extends StatelessWidget {
  const DaymarkApp({super.key, required this.viewModel});

  final HabitViewModel viewModel;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Daymark',
    debugShowCheckedModeBanner: false,
    theme: DaymarkTheme.light,
    darkTheme: DaymarkTheme.dark,
    themeMode: ThemeMode.system,
    home: DaymarkHomeShell(viewModel: viewModel),
  );
}
