class StreakTracker {
  static int calculateStreak(List<DateTime> dates) {
    if (dates.isEmpty) return 0;

    // Sort dates in descending order
    final sortedDates = dates.map((d) => _normalizeDate(d)).toSet().toList()
      ..sort((a, b) => b.compareTo(a));

    final today = _normalizeDate(DateTime.now());
    
    // Check if the most recent entry is today or yesterday
    final mostRecent = sortedDates.first;
    final daysSinceLastEntry = today.difference(mostRecent).inDays;
    
    if (daysSinceLastEntry > 1) {
      return 0; // Streak broken
    }

    int streak = 0;
    DateTime expectedDate = today;

    for (var date in sortedDates) {
      final diff = expectedDate.difference(date).inDays;
      if (diff == 0) {
        streak++;
        expectedDate = date.subtract(const Duration(days: 1));
      } else if (diff == 1) {
        // Skip if we're checking today but entry is yesterday
        expectedDate = date;
        streak++;
        expectedDate = date.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String getStreakEmoji(int streak) {
    if (streak >= 30) return '🔥🔥🔥';
    if (streak >= 14) return '🔥🔥';
    if (streak >= 7) return '🔥';
    if (streak >= 3) return '⚡';
    return '✨';
  }
}
