import 'package:flutter/foundation.dart';

import '../../../core/utils/date_labels.dart';
import '../data/habit_repository.dart';
import '../domain/habit.dart';

class HabitViewModel extends ChangeNotifier {
  HabitViewModel({required this.repository, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    _selectedDay = today;
  }

  final HabitRepository repository;
  final DateTime Function() _clock;

  List<Habit> _habits = <Habit>[];
  late DateTime _selectedDay;
  bool _isLoading = true;
  bool _isExampleData = false;
  int _selectedTab = 0;
  String? _errorMessage;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  DateTime get today => DateLabels.day(_clock());
  DateTime get selectedDay => _selectedDay;
  bool get isLoading => _isLoading;
  bool get isExampleData => _isExampleData;
  int get selectedTab => _selectedTab;
  String? get errorMessage => _errorMessage;

  List<DateTime> get thisWeek => DateLabels.week(today);

  int get completedOnSelectedDay =>
      _habits.where((habit) => habit.isCompletedOn(_selectedDay)).length;

  int get completedThisWeek =>
      thisWeek.fold(0, (total, date) => total + completionsOn(date));

  int get expectedThisWeek =>
      _habits.length * thisWeek.where((date) => !date.isAfter(today)).length;

  double get weeklyCompletionRate =>
      expectedThisWeek == 0 ? 0 : completedThisWeek / expectedThisWeek;

  List<int> get dailyCompletionCounts =>
      thisWeek.map(completionsOn).toList(growable: false);

  int completionsOn(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final savedHabits = await repository.load();
      if (savedHabits == null) {
        _habits = Habit.exampleHabits(today);
        _isExampleData = true;
      } else {
        _habits = savedHabits;
        _isExampleData = false;
      }
    } catch (_) {
      _habits = <Habit>[];
      _errorMessage =
          'Saved habits could not be loaded. You can still add a habit.';
    }

    _isLoading = false;
    notifyListeners();
  }

  void selectTab(int index) {
    if (index == _selectedTab) return;
    _selectedTab = index;
    notifyListeners();
  }

  void selectDay(DateTime date) {
    final selected = DateLabels.day(date);
    if (selected.isAfter(today) ||
        DateLabels.startOfWeek(selected) != DateLabels.startOfWeek(today)) {
      return;
    }
    _selectedDay = selected;
    notifyListeners();
  }

  Future<void> addHabit(String name, HabitCategory category) async {
    final habit = Habit(
      id: '${_clock().microsecondsSinceEpoch}-${_habits.length}',
      name: name.trim(),
      category: category,
    );
    await _commit(<Habit>[..._habits, habit]);
  }

  Future<void> updateHabit(Habit updated) async {
    final next = _habits
        .map((habit) => habit.id == updated.id ? updated : habit)
        .toList(growable: false);
    await _commit(next);
  }

  Future<void> deleteHabit(String id) async {
    final next = _habits
        .where((habit) => habit.id != id)
        .toList(growable: false);
    await _commit(next);
  }

  Future<void> toggleCompletion(String id, [DateTime? date]) async {
    final targetDate = DateLabels.day(date ?? _selectedDay);
    if (targetDate.isAfter(today)) return;
    final next = _habits
        .map((habit) => habit.id == id ? habit.toggleOn(targetDate) : habit)
        .toList(growable: false);
    await _commit(next);
  }

  void dismissError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _commit(List<Habit> next) async {
    final previous = _habits;
    final wasExampleData = _isExampleData;
    _habits = next;
    _isExampleData = false;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.save(_habits);
    } catch (_) {
      _habits = previous;
      _isExampleData = wasExampleData;
      _errorMessage = 'Changes could not be saved. Please try again.';
      notifyListeners();
    }
  }
}
