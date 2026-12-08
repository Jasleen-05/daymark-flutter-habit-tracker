import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app/daymark_app.dart';
import 'features/habits/data/habit_repository.dart';
import 'features/habits/state/habit_view_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final viewModel = HabitViewModel(
    repository: SharedPreferencesHabitRepository(),
  );
  unawaited(viewModel.load());
  runApp(DaymarkApp(viewModel: viewModel));
}
