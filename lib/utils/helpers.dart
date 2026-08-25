import 'dart:math';

/// Utility helper functions for the Hippo app.
abstract class AppHelpers {
  /// 1. Formats a DateTime into a string like "25 August 2026".
  static String formatDate(DateTime date) {
    const months = [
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  /// 2. Formats a DateTime into a time string like "7:00 AM".
  static String formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  /// 3. Returns a greeting string ("Good Morning", "Good Afternoon", "Good Evening").
  static String getGreeting([DateTime? time]) {
    final hour = (time ?? DateTime.now()).hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// 4. Calculates age in completed years from birthDate.
  static int calculateAge(DateTime birthDate, [DateTime? currentDate]) {
    final today = currentDate ?? DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  /// 5. Generates a unique string ID.
  static String generateId() {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final random = Random().nextInt(0xFFFFFF).toRadixString(36);
    return '$timestamp-$random';
  }

  /// 6. Validates if a string is a valid email address.
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
    );
    return emailRegex.hasMatch(email.trim());
  }

  /// 7. Validates if a string is a valid phone number.
  static bool isValidPhone(String phone) {
    final cleanPhone = phone.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');
    return phoneRegex.hasMatch(cleanPhone);
  }

  /// 8. Checks if a DateTime represents today.
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// 9. Calculates the absolute number of days between two dates.
  static int daysBetween(DateTime start, DateTime end) {
    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(end.year, end.month, end.day);
    return endDate.difference(startDate).inDays.abs();
  }

  /// 10. Gets the full day name (e.g. "Monday").
  static String getDayName(DateTime date) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[date.weekday - 1];
  }

  /// 11. Gets uppercase initials from a name (e.g. "Rahul Sharma" → "RS").
  static String getInitials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      return parts.first.substring(0, min(2, parts.first.length)).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// 12. Calculates adherence rate percentage (taken / total * 100).
  static double calculateAdherenceRate(num taken, num total) {
    if (total <= 0) return 0.0;
    final rate = (taken / total) * 100;
    return double.parse(rate.toStringAsFixed(1));
  }

  /// 13. Returns time window string for time of day options (e.g. "6-8 AM").
  static String getTimeWindow(String timeOfDay) {
    final key = timeOfDay.toLowerCase();
    if (key.contains('morning')) return '6-8 AM';
    if (key.contains('afternoon')) return '12-2 PM';
    if (key.contains('night')) return '7-9 PM';
    if (key.contains('bedtime')) return '10-11 PM';
    return '';
  }

  /// 14. Checks if a dose scheduled time is within a 30-minute window of now.
  static bool isDoseTimeNow(
    DateTime scheduledTime, [
    DateTime? currentTime,
    int windowMinutes = 30,
  ]) {
    final now = currentTime ?? DateTime.now();
    final difference = now.difference(scheduledTime).inMinutes.abs();
    return difference <= windowMinutes;
  }
}

// Top-level function exports for direct call convenience
String formatDate(DateTime date) => AppHelpers.formatDate(date);
String formatTime(DateTime time) => AppHelpers.formatTime(time);
String getGreeting([DateTime? time]) => AppHelpers.getGreeting(time);
int calculateAge(DateTime birthDate, [DateTime? currentDate]) =>
    AppHelpers.calculateAge(birthDate, currentDate);
String generateId() => AppHelpers.generateId();
bool isValidEmail(String email) => AppHelpers.isValidEmail(email);
bool isValidPhone(String phone) => AppHelpers.isValidPhone(phone);
bool isToday(DateTime date) => AppHelpers.isToday(date);
int daysBetween(DateTime start, DateTime end) =>
    AppHelpers.daysBetween(start, end);
String getDayName(DateTime date) => AppHelpers.getDayName(date);
String getInitials(String name) => AppHelpers.getInitials(name);
double calculateAdherenceRate(num taken, num total) =>
    AppHelpers.calculateAdherenceRate(taken, total);
String getTimeWindow(String timeOfDay) => AppHelpers.getTimeWindow(timeOfDay);
bool isDoseTimeNow(
  DateTime scheduledTime, [
  DateTime? currentTime,
  int windowMinutes = 30,
]) =>
    AppHelpers.isDoseTimeNow(scheduledTime, currentTime, windowMinutes);
