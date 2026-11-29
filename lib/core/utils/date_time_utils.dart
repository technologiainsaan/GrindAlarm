import 'package:intl/intl.dart';

class DateTimeUtils {
  static final DateFormat _timeFormat = DateFormat('hh:mm a');
  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');

  static String formatTime(DateTime dateTime) {
    return _timeFormat.format(dateTime);
  }

  static String formatDate(DateTime dateTime) {
    return _dateFormat.format(dateTime);
  }

  static bool isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  static bool isTomorrow(DateTime dateTime) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return dateTime.year == tomorrow.year &&
        dateTime.month == tomorrow.month &&
        dateTime.day == tomorrow.day;
  }

  static bool isPast(DateTime dateTime) {
    return dateTime.isBefore(DateTime.now());
  }

  static String formatDeadline(DateTime dateTime) {
    final timeStr = formatTime(dateTime);
    if (isToday(dateTime)) {
      return 'Today at $timeStr';
    } else if (isTomorrow(dateTime)) {
      return 'Tomorrow at $timeStr';
    } else {
      return '${DateFormat('MMM d').format(dateTime)} at $timeStr';
    }
  }

  static String getRelativeRemaining(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);

    if (difference.isNegative) {
      final pastDiff = difference.abs();
      if (pastDiff.inMinutes < 60) {
        return 'Overdue by ${pastDiff.inMinutes}m';
      } else if (pastDiff.inHours < 24) {
        return 'Overdue by ${pastDiff.inHours}h ${pastDiff.inMinutes % 60}m';
      } else {
        return 'Overdue by ${pastDiff.inDays}d';
      }
    } else {
      if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m left';
      } else if (difference.inHours < 24) {
        final hours = difference.inHours;
        final mins = difference.inMinutes % 60;
        return mins > 0 ? '${hours}h ${mins}m left' : '${hours}h left';
      } else {
        final days = difference.inDays;
        final hours = difference.inHours % 24;
        return hours > 0 ? '${days}d ${hours}h left' : '${days}d left';
      }
    }
  }
}
