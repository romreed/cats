import 'package:intl/intl.dart';

//utilities for working with dates
class DateUtils {

  static final DateFormat _dateKeyFormatter = DateFormat('yyyy-MM-dd');
  static final DateFormat _dateFormatter = DateFormat('dd.MM.yyyy');
  static final DateFormat _dateTimeFormatter = DateFormat('dd.MM.yyyy HH:mm');
  static final DateFormat _timeFormatter = DateFormat('HH:mm');

  // get datetime in yyyy-MM-dd
  static String getDateKey(DateTime date) => _dateKeyFormatter.format(date);

  //get datetime without time (only year, month, day)
  static DateTime stripTime(DateTime date) => DateTime(date.year, date.month, date.day);

  // check if the date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    final today = stripTime(now);
    final compareDate = stripTime(date);
    return compareDate == today;
  }

  // check if a date is yesterday
  static bool isYesterday(DateTime date) {
    final now = DateTime.now();
    final yesterday = stripTime(now).subtract(const Duration(days: 1));
    final compareDate = stripTime(date);
    return compareDate == yesterday;
  }

  //human-readable date stamp (Today, Yesterday, N days ago)
  static String getDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = stripTime(now);
    final compareDate = stripTime(date);

    if (compareDate == today) {
      return 'Today';
    } else if (compareDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      final difference = today.difference(compareDate).inDays;
      return '$difference days ago';
    }
  }

  //get datetime in dd.MM.yyyy
  static String formatDate(DateTime date) => _dateFormatter.format(date);

  //get datetime in dd.MM.yyyy HH:mm
  static String formatDateTime(DateTime date) => _dateTimeFormatter.format(date);

  //get datetime in HH:mm
  static String formatTime(DateTime date) => _timeFormatter.format(date);
}
