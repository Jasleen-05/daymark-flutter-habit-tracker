class DateLabels {
  const DateLabels._();

  static const weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static DateTime day(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String key(DateTime date) {
    final value = day(date);
    final month = value.month.toString().padLeft(2, '0');
    final dayString = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$dayString';
  }

  static DateTime startOfWeek(DateTime date) =>
      day(date).subtract(Duration(days: date.weekday - DateTime.monday));

  static List<DateTime> week(DateTime date) {
    final start = startOfWeek(date);
    return List<DateTime>.generate(
      7,
      (index) => start.add(Duration(days: index)),
    );
  }

  static String weekdayShort(DateTime date) =>
      weekdays[date.weekday - 1].substring(0, 3);

  static String weekday(DateTime date) => weekdays[date.weekday - 1];

  static String monthShort(DateTime date) =>
      months[date.month - 1].substring(0, 3);

  static String dateHeading(DateTime date) =>
      '${weekday(date)}, ${monthShort(date)} ${date.day}';

  static String monthYear(DateTime date) =>
      '${months[date.month - 1]} ${date.year}';
}
