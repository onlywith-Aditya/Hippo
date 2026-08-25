import 'dart:math';
import '../utils/helpers.dart';

/// Represents a user profile in the Hippo application.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String password;
  final int age;
  final String gender; // "Male" / "Female" / "Other"
  final String? profilePicture;
  final String emergencyContactName;
  final String emergencyContactRelation; // "Mother", "Father", "Spouse", etc.
  final String emergencyContactPhone;
  final String? doctorName;
  final String? doctorPhone;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.age,
    required this.gender,
    this.profilePicture,
    required this.emergencyContactName,
    required this.emergencyContactRelation,
    required this.emergencyContactPhone,
    this.doctorName,
    this.doctorPhone,
    required this.createdAt,
  });

  /// Factory constructor to create a UserModel from JSON map.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      age: (json['age'] as num?)?.toInt() ?? 0,
      gender: json['gender'] as String? ?? 'Other',
      profilePicture: json['profilePicture'] as String?,
      emergencyContactName: json['emergencyContactName'] as String? ?? '',
      emergencyContactRelation:
          json['emergencyContactRelation'] as String? ?? '',
      emergencyContactPhone: json['emergencyContactPhone'] as String? ?? '',
      doctorName: json['doctorName'] as String?,
      doctorPhone: json['doctorPhone'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  /// Converts this UserModel instance into a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'age': age,
      'gender': gender,
      'profilePicture': profilePicture,
      'emergencyContactName': emergencyContactName,
      'emergencyContactRelation': emergencyContactRelation,
      'emergencyContactPhone': emergencyContactPhone,
      'doctorName': doctorName,
      'doctorPhone': doctorPhone,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Creates a copy of this UserModel with updated values.
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    int? age,
    String? gender,
    String? profilePicture,
    String? emergencyContactName,
    String? emergencyContactRelation,
    String? emergencyContactPhone,
    String? doctorName,
    String? doctorPhone,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      profilePicture: profilePicture ?? this.profilePicture,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactRelation:
          emergencyContactRelation ?? this.emergencyContactRelation,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      doctorName: doctorName ?? this.doctorName,
      doctorPhone: doctorPhone ?? this.doctorPhone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Gets the initials of the user's name (e.g., "Rahul Sharma" -> "RS").
  String getInitials() {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      return parts.first.substring(0, min(2, parts.first.length)).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  // --- Validation Helpers ---

  /// Validates name (required, min 3 characters).
  static bool validateName(String name) => name.trim().length >= 3;

  /// Validates email format.
  static bool validateEmail(String email) => AppHelpers.isValidEmail(email);

  /// Validates age (> 0 and < 120).
  static bool validateAge(int age) => age > 0 && age < 120;

  /// Validates phone number (10+ digits).
  static bool validatePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10;
  }

  /// Instance validation checks
  bool get isNameValid => validateName(name);
  bool get isEmailValid => validateEmail(email);
  bool get isAgeValid => validateAge(age);
  bool get isEmergencyPhoneValid => validatePhone(emergencyContactPhone);

  /// Returns true if all required user fields pass validation.
  bool get isValid =>
      isNameValid && isEmailValid && isAgeValid && isEmergencyPhoneValid;

  /// Returns a list of validation error messages, empty if valid.
  List<String> validate() {
    final errors = <String>[];
    if (!isNameValid) {
      errors.add('Name is required and must be at least 3 characters.');
    }
    if (!isEmailValid) {
      errors.add('Please enter a valid email address.');
    }
    if (!isAgeValid) {
      errors.add('Age must be between 1 and 119.');
    }
    if (!isEmergencyPhoneValid) {
      errors.add('Emergency contact phone must contain at least 10 digits.');
    }
    return errors;
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, age: $age, gender: $gender)';
  }
}
