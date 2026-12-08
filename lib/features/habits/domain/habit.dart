import '../../../core/utils/date_labels.dart';

enum HabitCategory { movement, mindfulness, health, learning }

extension HabitCategoryLabel on HabitCategory {
  String get label => switch (this) {
    HabitCategory.movement => 'Movement',
    HabitCategory.mindfulness => 'Mindfulness',
    HabitCategory.health => 'Health',
    HabitCategory.learning => 'Learning',
  };
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.category,
    this.completedDates = const <String>{},
  });

  final String id;
  final String name;
  final HabitCategory category;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) =>
      completedDates.contains(DateLabels.key(date));

  Habit toggleOn(DateTime date) {
    final dates = Set<String>.of(completedDates);
    final key = DateLabels.key(date);
    if (!dates.add(key)) {
      dates.remove(key);
    }
    return copyWith(completedDates: dates);
  }

  int streakThrough(DateTime date) {
    var cursor = DateLabels.day(date);
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Habit copyWith({
    String? name,
    HabitCategory? category,
    Set<String>? completedDates,
  }) => Habit(
    id: id,
    name: name ?? this.name,
    category: category ?? this.category,
    completedDates: completedDates ?? this.completedDates,
  );

  Map<String, Object> toJson() => <String, Object>{
    'id': id,
    'name': name,
    'category': category.name,
    'completedDates': completedDates.toList()..sort(),
  };

  factory Habit.fromJson(Map<String, Object?> json) {
    final categoryName = json['category'] as String;
    return Habit(
      id: json['id'] as String,
      name: json['name'] as String,
      category: HabitCategory.values.byName(categoryName),
      completedDates: Set<String>.from(json['completedDates'] as List<Object?>),
    );
  }

  static List<Habit> exampleHabits(DateTime today) {
    Set<String> dates(Iterable<int> daysAgo) => daysAgo
        .map((offset) => DateLabels.key(today.subtract(Duration(days: offset))))
        .toSet();

    return <Habit>[
      Habit(
        id: 'sample-walk',
        name: 'Morning walk',
        category: HabitCategory.movement,
        completedDates: dates(<int>[1, 2, 3, 5, 6]),
      ),
      Habit(
        id: 'sample-breathe',
        name: 'Take five quiet minutes',
        category: HabitCategory.mindfulness,
        completedDates: dates(<int>[0, 1, 2, 4, 6]),
      ),
      Habit(
        id: 'sample-read',
        name: 'Read a few pages',
        category: HabitCategory.learning,
        completedDates: dates(<int>[0, 2, 3, 5]),
      ),
    ];
  }
}
