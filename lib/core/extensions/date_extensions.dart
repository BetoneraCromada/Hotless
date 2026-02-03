import 'package:intl/intl.dart';

/// DateTime extension methods
extension DateTimeExtensions on DateTime {
  /// Formats the date as dd/MM/yyyy
  String get formatDate {
    return DateFormat('dd/MM/yyyy').format(this);
  }

  /// Formats the date as dd/MM/yyyy HH:mm
  String get formatDateTime {
    return DateFormat('dd/MM/yyyy HH:mm').format(this);
  }

  /// Formats the date as HH:mm
  String get formatTime {
    return DateFormat('HH:mm').format(this);
  }

  /// Formats the date as dd de MMMM de yyyy
  String get formatDateLong {
    return DateFormat("dd 'de' MMMM 'de' yyyy", 'pt_BR').format(this);
  }

  /// Formats the date as MMMM yyyy
  String get formatMonthYear {
    return DateFormat('MMMM yyyy', 'pt_BR').format(this);
  }

  /// Formats the date as weekday, dd de MMMM
  String get formatWeekdayDate {
    return DateFormat("EEEE, dd 'de' MMMM", 'pt_BR').format(this);
  }

  /// Formats the date relative to now (today, yesterday, etc.)
  String get formatRelative {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(year, month, day);
    final difference = date.difference(today).inDays;

    if (difference == 0) {
      return 'Hoje';
    } else if (difference == 1) {
      return 'Amanhã';
    } else if (difference == -1) {
      return 'Ontem';
    } else if (difference > 0 && difference <= 7) {
      return DateFormat('EEEE', 'pt_BR').format(this);
    } else {
      return formatDate;
    }
  }

  /// Returns true if the date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Returns true if the date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Returns true if the date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Returns true if the date is in the past
  bool get isPast {
    return isBefore(DateTime.now());
  }

  /// Returns true if the date is in the future
  bool get isFuture {
    return isAfter(DateTime.now());
  }

  /// Returns the start of the day (00:00:00)
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }

  /// Returns the end of the day (23:59:59.999)
  DateTime get endOfDay {
    return DateTime(year, month, day, 23, 59, 59, 999);
  }

  /// Returns the start of the week (Monday)
  DateTime get startOfWeek {
    final daysFromMonday = weekday - 1;
    return subtract(Duration(days: daysFromMonday)).startOfDay;
  }

  /// Returns the end of the week (Sunday)
  DateTime get endOfWeek {
    final daysUntilSunday = 7 - weekday;
    return add(Duration(days: daysUntilSunday)).endOfDay;
  }

  /// Returns the start of the month
  DateTime get startOfMonth {
    return DateTime(year, month, 1);
  }

  /// Returns the end of the month
  DateTime get endOfMonth {
    return DateTime(year, month + 1, 0, 23, 59, 59, 999);
  }

  /// Returns the number of days in the current month
  int get daysInMonth {
    return DateTime(year, month + 1, 0).day;
  }

  /// Adds business days (excluding weekends)
  DateTime addBusinessDays(int days) {
    var result = this;
    var remaining = days.abs();
    final direction = days >= 0 ? 1 : -1;

    while (remaining > 0) {
      result = result.add(Duration(days: direction));
      if (result.weekday != DateTime.saturday &&
          result.weekday != DateTime.sunday) {
        remaining--;
      }
    }

    return result;
  }

  /// Calculates the difference in days between two dates
  int daysDifference(DateTime other) {
    return DateTime(year, month, day)
        .difference(DateTime(other.year, other.month, other.day))
        .inDays;
  }

  /// Calculates the difference in months between two dates
  int monthsDifference(DateTime other) {
    return (year - other.year) * 12 + (month - other.month);
  }

  /// Returns true if the date is the same day as another date
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Returns true if the date is in the same month as another date
  bool isSameMonth(DateTime other) {
    return year == other.year && month == other.month;
  }

  /// Returns true if the date is in the same year as another date
  bool isSameYear(DateTime other) {
    return year == other.year;
  }

  /// Returns true if the date is between two dates (inclusive)
  bool isBetween(DateTime start, DateTime end) {
    final thisDate = startOfDay;
    final startDate = start.startOfDay;
    final endDate = end.startOfDay;
    return (thisDate.isAtSameMomentAs(startDate) ||
            thisDate.isAfter(startDate)) &&
        (thisDate.isAtSameMomentAs(endDate) || thisDate.isBefore(endDate));
  }
}

/// Nullable DateTime extension methods
extension NullableDateTimeExtensions on DateTime? {
  /// Returns true if the date is null
  bool get isNull {
    return this == null;
  }

  /// Returns the formatted date or a default value
  String formatDateOr(String defaultValue) {
    return this?.formatDate ?? defaultValue;
  }

  /// Returns the formatted date time or a default value
  String formatDateTimeOr(String defaultValue) {
    return this?.formatDateTime ?? defaultValue;
  }
}
