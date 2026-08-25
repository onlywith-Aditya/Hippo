// ignore_for_file: constant_identifier_names

/// Constants for the Hippo application.
abstract class AppConstants {
  // App Info
  static const String appName = 'Hippo';
  static const String appTagline = 'Never Miss a Dose Again';
  static const String appVersion = '1.0.0';

  // Uppercase Constants
  static const String APP_NAME = 'Hippo';
  static const String APP_TAGLINE = 'Never Miss a Dose Again';
  static const String APP_VERSION = '1.0.0';

  // Frequency Options
  static const String daily = 'Daily';
  static const String alternateDays = 'Alternate Days';
  static const String weekly = 'Weekly';
  static const String custom = 'Custom';

  static const List<String> frequencyOptions = [
    daily,
    alternateDays,
    weekly,
    custom,
  ];

  // Timing Options
  static const String beforeFood = 'Before Food';
  static const String afterFood = 'After Food';
  static const String noRelation = 'No Relation';

  static const List<String> timingOptions = [
    beforeFood,
    afterFood,
    noRelation,
  ];

  // Time of Day Options
  static const String morning = 'Morning (6-8 AM)';
  static const String afternoon = 'Afternoon (12-2 PM)';
  static const String night = 'Night (7-9 PM)';
  static const String bedtime = 'Bedtime (10-11 PM)';

  static const List<String> timeOfDayOptions = [
    morning,
    afternoon,
    night,
    bedtime,
  ];

  // Duration Options
  static const String ongoing = 'Ongoing';
  static const String fixed = 'Fixed Period';

  static const List<String> durationOptions = [
    ongoing,
    fixed,
  ];

  // Dose Status
  static const String pending = 'Pending';
  static const String taken = 'Taken';
  static const String missed = 'Missed';
  static const String snoozed = 'Snoozed';

  static const List<String> doseStatusOptions = [
    pending,
    taken,
    missed,
    snoozed,
  ];

  // Days of Week
  static const List<String> daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  // Dosage Units
  static const List<String> dosageUnits = [
    'mg',
    'ml',
    'tablet',
    'capsule',
    'drops',
    'IU',
    'mcg',
  ];

  // Storage Keys
  static const String userBox = 'user';
  static const String medicineBox = 'medicine';
  static const String doseBox = 'dose';
  static const String sessionKey = 'isLoggedIn';
}

// Top-level constants for direct import convenience
const String APP_NAME = AppConstants.APP_NAME;
const String APP_TAGLINE = AppConstants.APP_TAGLINE;
const String APP_VERSION = AppConstants.APP_VERSION;
