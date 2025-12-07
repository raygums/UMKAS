import 'package:flutter/material.dart';

class DateRangeUtils {
  /// Get date range based on period filter
  static DateTimeRange getDateRange(String period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    switch (period) {
      case 'Hari ini':
        return DateTimeRange(
          start: today,
          end: today.add(const Duration(days: 1)).subtract(const Duration(seconds: 1)),
        );
      
      case 'Minggu ini':
        final weekStart = today.subtract(Duration(days: today.weekday - 1));
        final weekEnd = weekStart.add(const Duration(days: 7)).subtract(const Duration(seconds: 1));
        return DateTimeRange(start: weekStart, end: weekEnd);
      
      case 'Bulan ini':
        final monthStart = DateTime(now.year, now.month, 1);
        final monthEnd = DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));
        return DateTimeRange(start: monthStart, end: monthEnd);
      
      case 'Tahun ini':
        final yearStart = DateTime(now.year, 1, 1);
        final yearEnd = DateTime(now.year + 1, 1, 1).subtract(const Duration(seconds: 1));
        return DateTimeRange(start: yearStart, end: yearEnd);
      
      // Untuk reports dengan periode berbeda
      case 'Harian':
        return DateTimeRange(
          start: today,
          end: today.add(const Duration(days: 1)).subtract(const Duration(seconds: 1)),
        );
      
      case 'Mingguan':
        final weekStart = today.subtract(Duration(days: today.weekday - 1));
        final weekEnd = weekStart.add(const Duration(days: 7)).subtract(const Duration(seconds: 1));
        return DateTimeRange(start: weekStart, end: weekEnd);
      
      case 'Bulanan':
        final monthStart = DateTime(now.year, now.month, 1);
        final monthEnd = DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));
        return DateTimeRange(start: monthStart, end: monthEnd);
      
      default:
        final monthStart = DateTime(now.year, now.month, 1);
        final monthEnd = DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));
        return DateTimeRange(start: monthStart, end: monthEnd);
    }
  }

  /// Check if date is within range
  static bool isWithinRange(DateTime date, DateTimeRange range) {
    return date.isAfter(range.start) && date.isBefore(range.end.add(const Duration(seconds: 1)));
  }

  /// Get label for date range
  static String getDateRangeLabel(DateTimeRange range) {
    final startFormat = '${range.start.day}/${range.start.month}/${range.start.year}';
    final endFormat = '${range.end.day}/${range.end.month}/${range.end.year}';
    return '$startFormat - $endFormat';
  }
}
