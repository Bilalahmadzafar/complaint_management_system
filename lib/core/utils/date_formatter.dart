import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return formatDate(date);
    }
  }

  static String formatSlaDeadline(DateTime dueAt) {
    final now = DateTime.now();
    final difference = dueAt.difference(now);

    if (difference.isNegative) {
      final overdue = now.difference(dueAt);
      if (overdue.inHours < 24) {
        return 'Overdue by ${overdue.inHours}h';
      }
      return 'Overdue by ${overdue.inDays}d';
    }

    if (difference.inHours < 1) {
      return 'Due in ${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return 'Due in ${difference.inHours}h';
    } else {
      return 'Due in ${difference.inDays}d';
    }
  }

  static bool isOverdue(DateTime dueAt) {
    return DateTime.now().isAfter(dueAt);
  }

  static String formatTicketDate(DateTime date) {
    return DateFormat('yyyyMMdd').format(date);
  }
}