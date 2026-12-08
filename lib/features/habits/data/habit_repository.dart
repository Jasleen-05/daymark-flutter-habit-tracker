import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/habit.dart';

abstract interface class HabitRepository {
  Future<List<Habit>?> load();

  Future<void> save(List<Habit> habits);
}

class SharedPreferencesHabitRepository implements HabitRepository {
  SharedPreferencesHabitRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _storageKey = 'daymark.habits.v1';
  final SharedPreferencesAsync _preferences;

  @override
  Future<List<Habit>?> load() async {
    final savedJson = await _preferences.getString(_storageKey);
    if (savedJson == null) return null;

    final decoded = jsonDecode(savedJson);
    if (decoded is! List<Object?>) {
      throw const FormatException('Saved habits must be a JSON list.');
    }

    return decoded
        .map((item) => Habit.fromJson(Map<String, Object?>.from(item as Map)))
        .toList(growable: false);
  }

  @override
  Future<void> save(List<Habit> habits) async {
    final json = jsonEncode(habits.map((habit) => habit.toJson()).toList());
    await _preferences.setString(_storageKey, json);
  }
}
