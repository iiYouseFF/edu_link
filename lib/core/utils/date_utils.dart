import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String relative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(date);
  }

  static String full(DateTime date) => DateFormat('MMM d, yyyy').format(date);

  static String withTime(DateTime date) =>
      DateFormat('MMM d, yyyy • h:mm a').format(date);

  static String shortDate(DateTime date) => DateFormat('MMM d').format(date);

  static String dayOfWeek(DateTime date) => DateFormat('EEEE').format(date);

  static String monthYear(DateTime date) => DateFormat('MMMM yyyy').format(date);

  static bool isOverdue(DateTime dueAt) => dueAt.isBefore(DateTime.now());

  static String countdown(DateTime dueAt) {
    final diff = dueAt.difference(DateTime.now());
    if (diff.isNegative) return 'Overdue';
    if (diff.inDays > 0) return '${diff.inDays}d left';
    if (diff.inHours > 0) return '${diff.inHours}h left';
    return '${diff.inMinutes}m left';
  }
}
