import 'package:daymark/features/habits/data/habit_repository.dart';
import 'package:daymark/features/habits/domain/habit.dart';

class FakeHabitRepository implements HabitRepository {
  FakeHabitRepository({this.savedHabits});

  List<Habit>? savedHabits;
  bool failOnSave = false;
  int saveCount = 0;

  @override
  Future<List<Habit>?> load() async => savedHabits;

  @override
  Future<void> save(List<Habit> habits) async {
    saveCount++;
    if (failOnSave) throw StateError('The test save failed.');
    savedHabits = List<Habit>.of(habits);
  }
}
