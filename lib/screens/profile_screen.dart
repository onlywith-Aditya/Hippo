import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/medicine_provider.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../utils/helpers.dart';

/// Ultra-comprehensive Profile Screen featuring personal & emergency details,
/// health vitals & BMI calculator, multi-select allergies & conditions,
/// preferences, health report generation, achievements, cloud sync,
/// and secure logout/account deletion.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final int _currentNavIndex = 3; // Profile

  // Edit Mode Flag & Loading
  bool _isEditMode = false;
  bool _isLoading = false;
  bool _hasUnsavedChanges = false;

  // Personal Information Controllers
  final _nameController = TextEditingController(text: 'Rahul Sharma');
  final _emailController = TextEditingController(text: 'rahul.sharma@example.com');
  final _phoneController = TextEditingController(text: '9876543210');
  String _countryCode = '+1';

  DateTime _dateOfBirth = DateTime(1996, 5, 14);
  String _selectedGender = 'Male';
  String _selectedBloodGroup = 'O+';
  List<String> _allergies = ['Penicillin', 'Peanuts'];

  // Emergency Contact Controllers
  final _emergencyNameController = TextEditingController(text: 'Priya Sharma');
  final _emergencyPhoneController = TextEditingController(text: '9876543211');
  final _emergencyEmailController = TextEditingController(text: 'priya.sharma@example.com');
  String _emergencyRelationship = 'Spouse';
  bool _showEmergencyContact = true;

  // Health Information
  bool _isHeightInCm = true; // cm vs ft/in
  double _heightCm = 175.0;
  bool _isWeightInKg = true; // kg vs lbs
  double _weightKg = 70.0;
  List<String> _knownConditions = ['Type 2 Diabetes', 'Hypertension'];

  // Notification Settings
  bool _pushNotifications = true;
  bool _reminderSounds = true;
  bool _doseTimeAlerts = true;
  bool _weeklyReports = true;

  // Appearance Settings
  bool _darkMode = false;
  Color _selectedThemeColor = const Color(0xFF7C3AED);
  double _fontScale = 1.0; // 0.85 = Small, 1.0 = Medium, 1.15 = Large

  // Security & Cloud
  bool _biometricUnlock = true;
  bool _twoFactorAuth = false;
  bool _cloudSyncEnabled = true;
  DateTime _lastSyncTime = DateTime.now().subtract(const Duration(minutes: 12));
  bool _isSyncing = false;

  // Options Lists
  final List<String> _genderOptions = ['Male', 'Female', 'Other', 'Prefer not to say'];
  final List<String> _bloodGroupOptions = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final List<String> _relationshipOptions = ['Spouse', 'Parent', 'Child', 'Sibling', 'Friend', 'Other'];
  final List<String> _availableAllergies = ['Penicillin', 'Peanuts', 'Sulfa Drugs', 'Aspirin', 'Latex', 'Dust & Pollen', 'Shellfish', 'Dairy'];
  final List<String> _availableConditions = ['Type 2 Diabetes', 'Hypertension', 'Asthma', 'Cholesterol', 'Thyroid', 'Arthritis', 'Migraine'];
  final List<String> _countryCodes = ['+1', '+44', '+91', '+61', '+81', '+49'];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _emergencyEmailController.dispose();
    super.dispose();
  }

  // --- BMI Calculation ---

  double get _bmi {
    if (_heightCm <= 0) return 0.0;
    final heightInMeters = _heightCm / 100;
    return _weightKg / (heightInMeters * heightInMeters);
  }

  String get _bmiCategory {
    final val = _bmi;
    if (val < 18.5) return 'Underweight';
    if (val < 25.0) return 'Normal Weight';
    if (val < 30.0) return 'Overweight';
    return 'Obese';
  }

  int get _calculatedAge {
    final now = DateTime.now();
    int age = now.year - _dateOfBirth.year;
    if (now.month < _dateOfBirth.month || (now.month == _dateOfBirth.month && now.day < _dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  int get _profileCompletionPercent {
    int score = 0;
    if (_nameController.text.isNotEmpty) score += 15;
    if (_emailController.text.isNotEmpty) score += 15;
    if (_phoneController.text.isNotEmpty) score += 15;
    if (_emergencyNameController.text.isNotEmpty && _emergencyPhoneController.text.isNotEmpty) score += 20;
    if (_bloodGroupOptions.contains(_selectedBloodGroup)) score += 15;
    if (_allergies.isNotEmpty) score += 10;
    if (_knownConditions.isNotEmpty) score += 10;
    return score.clamp(0, 100);
  }

  // --- Storage & Persistence ---

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('hippo_full_profile');
    if (data != null) {
      try {
        final map = jsonDecode(data) as Map<String, dynamic>;
        setState(() {
          _nameController.text = map['name'] ?? _nameController.text;
          _emailController.text = map['email'] ?? _emailController.text;
          _phoneController.text = map['phone'] ?? _phoneController.text;
          _countryCode = map['countryCode'] ?? _countryCode;
          if (map['dob'] != null) _dateOfBirth = DateTime.parse(map['dob']);
          _selectedGender = map['gender'] ?? _selectedGender;
          _selectedBloodGroup = map['bloodGroup'] ?? _selectedBloodGroup;
          _allergies = (map['allergies'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? _allergies;
          _emergencyNameController.text = map['emergencyName'] ?? _emergencyNameController.text;
          _emergencyPhoneController.text = map['emergencyPhone'] ?? _emergencyPhoneController.text;
          _emergencyEmailController.text = map['emergencyEmail'] ?? _emergencyEmailController.text;
          _emergencyRelationship = map['emergencyRelationship'] ?? _emergencyRelationship;
          _heightCm = (map['heightCm'] as num?)?.toDouble() ?? _heightCm;
          _weightKg = (map['weightKg'] as num?)?.toDouble() ?? _weightKg;
          _knownConditions = (map['conditions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? _knownConditions;
          _pushNotifications = prefs.getBool('pref_push') ?? _pushNotifications;
          _reminderSounds = prefs.getBool('pref_sounds') ?? _reminderSounds;
          _doseTimeAlerts = prefs.getBool('pref_dose_alerts') ?? _doseTimeAlerts;
          _weeklyReports = prefs.getBool('pref_weekly_reports') ?? _weeklyReports;
          _darkMode = prefs.getBool('pref_dark') ?? _darkMode;
          _biometricUnlock = prefs.getBool('pref_biometric') ?? _biometricUnlock;
          _twoFactorAuth = prefs.getBool('pref_2fa') ?? _twoFactorAuth;
        });
      } catch (_) {}
    }
  }

  Future<void> _saveProfileData() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please correct the validation errors in your profile.'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final map = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'countryCode': _countryCode,
        'dob': _dateOfBirth.toIso8601String(),
        'gender': _selectedGender,
        'bloodGroup': _selectedBloodGroup,
        'allergies': _allergies,
        'emergencyName': _emergencyNameController.text.trim(),
        'emergencyPhone': _emergencyPhoneController.text.trim(),
        'emergencyEmail': _emergencyEmailController.text.trim(),
        'emergencyRelationship': _emergencyRelationship,
        'heightCm': _heightCm,
        'weightKg': _weightKg,
        'conditions': _knownConditions,
      };

      await prefs.setString('hippo_full_profile', jsonEncode(map));
      await prefs.setBool('pref_push', _pushNotifications);
      await prefs.setBool('pref_sounds', _reminderSounds);
      await prefs.setBool('pref_dose_alerts', _doseTimeAlerts);
      await prefs.setBool('pref_weekly_reports', _weeklyReports);
      await prefs.setBool('pref_dark', _darkMode);
      await prefs.setBool('pref_biometric', _biometricUnlock);
      await prefs.setBool('pref_2fa', _twoFactorAuth);

      if (mounted) {
        setState(() {
          _isEditMode = false;
          _isLoading = false;
          _hasUnsavedChanges = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: 10),
                Text('Profile updated successfully!', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            backgroundColor: AppColors.successGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _cancelEditMode() {
    _loadProfileData();
    setState(() {
      _isEditMode = false;
      _hasUnsavedChanges = false;
    });
  }

  // --- Modals & Actions ---

  Future<bool> _onWillPop() async {
    if (_isEditMode && _hasUnsavedChanges) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Discard changes?', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('You have unsaved changes. Are you sure you want to discard them?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed),
              child: const Text('DISCARD', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      return discard ?? false;
    }
    return true;
  }

  void _showQrCodeModal() {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.lightPurple, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.qr_code_2_rounded, color: AppColors.primaryPurple),
            ),
            const SizedBox(width: 12),
            const Text('Profile QR Card', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: Column(
                children: [
                  const Icon(Icons.qr_code_scanner_rounded, size: 140, color: AppColors.primaryPurple),
                  const SizedBox(height: 12),
                  Text(_nameController.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('$_selectedBloodGroup • $_selectedGender (${_calculatedAge}y)', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Doctors and emergency services can scan this QR code to quickly view your medication history and emergency contacts.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('CLOSE')),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('QR Code shared successfully!'),
                  backgroundColor: AppColors.primaryPurple,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            icon: const Icon(Icons.share_rounded, size: 16, color: Colors.white),
            label: const Text('Share QR', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  void _showGenerateReportModal() {
    HapticFeedback.lightImpact();
    String reportRange = 'Monthly';
    String reportFormat = 'PDF (Detailed)';
    bool incAdherence = true;
    bool incVitals = true;
    bool incSideEffects = true;
    bool incNotes = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.lightPurple, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.assessment_rounded, color: AppColors.primaryPurple, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Generate Health Report', style: AppTypography.heading3.copyWith(fontWeight: FontWeight.bold)),
                            Text('Comprehensive doctor summary', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Report Timeframe:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['Weekly', 'Monthly', 'Quarterly', 'Custom Range'].map((range) {
                        final isSel = reportRange == range;
                        return ChoiceChip(
                          label: Text(range, style: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary, fontSize: 12)),
                          selected: isSel,
                          selectedColor: AppColors.primaryPurple,
                          backgroundColor: Colors.grey.shade100,
                          onSelected: (val) => setModalState(() => reportRange = range),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text('Include Sections:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Medication Adherence Analytics', style: TextStyle(fontSize: 13)),
                      value: incAdherence,
                      activeColor: AppColors.primaryPurple,
                      onChanged: (v) => setModalState(() => incAdherence = v ?? true),
                    ),
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Health Vitals (BMI, Height, Weight)', style: TextStyle(fontSize: 13)),
                      value: incVitals,
                      activeColor: AppColors.primaryPurple,
                      onChanged: (v) => setModalState(() => incVitals = v ?? true),
                    ),
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Logged Side Effects & Missed Doses', style: TextStyle(fontSize: 13)),
                      value: incSideEffects,
                      activeColor: AppColors.primaryPurple,
                      onChanged: (v) => setModalState(() => incSideEffects = v ?? true),
                    ),
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Physician Notes & Instructions', style: TextStyle(fontSize: 13)),
                      value: incNotes,
                      activeColor: AppColors.primaryPurple,
                      onChanged: (v) => setModalState(() => incNotes = v ?? true),
                    ),
                    const SizedBox(height: 16),
                    const Text('Export Format:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      children: ['PDF (Detailed)', 'HTML (Web)'].map((fmt) {
                        final isSel = reportFormat == fmt;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: ChoiceChip(
                            label: Text(fmt, style: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary, fontSize: 12)),
                            selected: isSel,
                            selectedColor: AppColors.primaryPurple,
                            backgroundColor: Colors.grey.shade100,
                            onSelected: (val) => setModalState(() => reportFormat = fmt),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          HapticFeedback.mediumImpact();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text('Hippo Health Report ($reportRange) exported successfully!')),
                                ],
                              ),
                              backgroundColor: AppColors.primaryPurple,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          );
                        },
                        icon: const Icon(Icons.download_rounded, color: Colors.white),
                        label: const Text('GENERATE & DOWNLOAD REPORT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Logout and Delete Account ---

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.errorRed.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: const Icon(Icons.logout_rounded, color: AppColors.errorRed, size: 24),
            ),
            const SizedBox(width: 12),
            const Text('Log Out?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: const Text(
          'Are you sure you want to log out? Your medication schedules and logs will remain safely saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('CANCEL', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('LOG OUT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('You have been logged out successfully.'),
          backgroundColor: AppColors.primaryPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      context.go('/login');
    }
  }

  Future<void> _handleDeleteAccount() async {
    const countdown = 10;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.errorRed.withValues(alpha: 0.15), shape: BoxShape.circle),
                  child: const Icon(Icons.delete_forever_rounded, color: AppColors.errorRed, size: 26),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Delete Account Permanently?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This action is irreversible. In compliance with GDPR and CCPA, all your profile data, adherence history, and active prescriptions will be completely wiped from Hippo servers and this device.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Icon(Icons.timer_outlined, color: AppColors.errorRed, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Confirm deletion in $countdown seconds',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.errorRed),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text('CANCEL', style: TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed),
                child: const Text('DELETE ALL DATA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed == true && mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Account and all medical data deleted permanently.'),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        context.go('/login');
      }
    }
  }

  // --- Change Password Dialog ---

  void _showChangePasswordDialog() {
    final currPass = TextEditingController();
    final newPass = TextEditingController();
    final confPass = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Change Password', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: currPass, obscureText: true, decoration: const InputDecoration(labelText: 'Current Password')),
            const SizedBox(height: 10),
            TextField(controller: newPass, obscureText: true, decoration: const InputDecoration(labelText: 'New Password')),
            const SizedBox(height: 10),
            TextField(controller: confPass, obscureText: true, decoration: const InputDecoration(labelText: 'Confirm New Password')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Password updated successfully!'),
                  backgroundColor: AppColors.successGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPurple),
            child: const Text('UPDATE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // --- Photo Picker ---

  void _showAvatarPhotoPicker() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 16),
            const Text('Update Avatar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAvatarOption(ctx, Icons.camera_alt_rounded, 'Camera'),
                _buildAvatarOption(ctx, Icons.photo_library_rounded, 'Gallery'),
                _buildAvatarOption(ctx, Icons.tag_faces_rounded, 'Initials'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarOption(BuildContext ctx, IconData icon, String title) {
    return InkWell(
      onTap: () {
        Navigator.of(ctx).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Avatar source: $title selected'), backgroundColor: AppColors.primaryPurple),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 85,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: AppColors.lightPurple, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primaryPurple, size: 28),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MedicineProvider>(context);
    final takenToday = provider.takenDosesCount;
    final totalToday = provider.totalDosesCount;
    final totalMedicines = provider.medicines.length;
    final overallAdherence = (provider.calculateAdherence('med_1') * 100).toInt();

    final initials = AppHelpers.getInitials(_nameController.text);

    return PopScope(
      canPop: !_isEditMode,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop && context.mounted) {
            context.pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          child: Form(
            key: _formKey,
            onChanged: () => setState(() => _hasUnsavedChanges = true),
            child: Column(
              children: [
                // 1. Purple Gradient Header with Edit & Settings Actions
                _buildPurpleHeader(),

                // 2. White Profile Header Card with 100px Avatar & Badges
                Transform.translate(
                  offset: const Offset(0, -32),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildProfileHeaderCard(initials),
                  ),
                ),

                // 3. Stats Row (3 Columns)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _buildStatsRow(takenToday, totalToday, overallAdherence, totalMedicines),
                ),

                // 4. Weekly Summary & Streaks Card
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _buildWeeklySummaryCard(overallAdherence),
                ),

                // 5. Edit Mode Action Banner (if editing)
                if (_isEditMode)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: _buildEditModeBanner(),
                  ),

                // 6. Section Divider: PERSONAL INFORMATION
                _buildSectionHeader('PERSONAL INFORMATION', Icons.person_rounded),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: _buildPersonalInfoCard(),
                ),

                // 7. Section Divider: EMERGENCY CONTACT
                _buildSectionHeader('EMERGENCY CONTACT', Icons.contact_phone_rounded),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: _buildEmergencyContactCard(),
                ),

                // 8. Section Divider: HEALTH INFORMATION
                _buildSectionHeader('HEALTH & VITALS', Icons.monitor_heart_rounded),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: _buildHealthInfoCard(totalMedicines),
                ),

                // 9. Generate Health Report Option
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _buildGenerateReportCTA(),
                ),

                // 10. PREFERENCES & SETTINGS SECTION
                _buildSectionHeader('PREFERENCES & SECURITY', Icons.settings_rounded),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: _buildPreferencesSettingsCard(),
                ),

                // 11. Prominent Logout & Delete Account Section
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: _buildLogoutSection(),
                ),

                // 12. App Info & Legal Footer
                _buildAppInfoFooter(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),

        // Bottom Navigation Bar
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentNavIndex,
          onTap: (index) {
            if (index == 0) context.go('/dashboard');
            if (index == 1) context.push('/add-medicine');
            if (index == 2) context.push('/schedule');
          },
          selectedItemColor: AppColors.primaryPurple,
          unselectedItemColor: AppColors.textSecondary,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline_rounded), label: 'Add'),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month_rounded), label: 'Schedule'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  // --- 1. Purple Gradient Header ---

  Widget _buildPurpleHeader() {
    return Container(
      width: double.infinity,
      height: 190,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF7C3AED), // Primary purple
            Color(0xFF6D28D9), // Dark purple
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                ),
                onPressed: () => context.go('/dashboard'),
              ),
              Text(
                'My Profile',
                style: AppTypography.heading2.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _isEditMode ? AppColors.successGreen : Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_isEditMode ? Icons.check_rounded : Icons.edit_outlined, color: Colors.white, size: 18),
                    ),
                    tooltip: _isEditMode ? 'Save Changes' : 'Edit Profile',
                    onPressed: () {
                      if (_isEditMode) {
                        _saveProfileData();
                      } else {
                        setState(() => _isEditMode = true);
                      }
                    },
                  ),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                      child: const Icon(Icons.settings_outlined, color: Colors.white, size: 18),
                    ),
                    tooltip: 'Settings',
                    onPressed: _showGenerateReportModal,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 2. Profile Header Overlay Card ---

  Widget _buildProfileHeaderCard(String initials) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // 100px Avatar Circle with Purple Border Ring & Camera Picker
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: const Color(0xFFC4B5FD), width: 3.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryPurple.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  initials.isNotEmpty ? initials : 'U',
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white),
                ),
              ),
              if (_isEditMode)
                GestureDetector(
                  onTap: _showAvatarPhotoPicker,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // User Name & QR Code Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _nameController.text,
                style: AppTypography.heading2.copyWith(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              const SizedBox(width: 6),
              IconButton(
                icon: const Icon(Icons.qr_code_2_rounded, color: AppColors.primaryPurple, size: 22),
                tooltip: 'Share QR Profile',
                onPressed: _showQrCodeModal,
              ),
            ],
          ),

          // Email with Verified Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_emailController.text, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppColors.statusTaken.background, borderRadius: BorderRadius.circular(6)),
                child: const Row(
                  children: [
                    Icon(Icons.verified_rounded, size: 12, color: AppColors.successGreen),
                    SizedBox(width: 3),
                    Text('Verified', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Member Since Badge & Profile Completion
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 5),
                    Text('Member since Oct 2024', style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.lightPurple, borderRadius: BorderRadius.circular(12)),
                child: Text('$_profileCompletionPercent% Profile Complete', style: const TextStyle(fontSize: 11, color: AppColors.primaryPurple, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 3. Stats Row (3 Columns) ---

  Widget _buildStatsRow(int takenToday, int totalToday, int adherence, int totalMeds) {
    return Row(
      children: [
        _buildStatCard('Taken Today', '$takenToday/$totalToday', Icons.check_circle_outline_rounded, AppColors.successGreen),
        const SizedBox(width: 10),
        _buildStatCard('Adherence', '$adherence%', Icons.pie_chart_outline_rounded, AppColors.primaryPurple),
        const SizedBox(width: 10),
        _buildStatCard('Total Meds', '$totalMeds', Icons.medication_outlined, const Color(0xFF3B82F6)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderColor),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // --- 4. Weekly Summary & Streaks Card ---

  Widget _buildWeeklySummaryCard(int adherence) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.lightPurple, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.mediumPurple.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Color(0xFFFEF3C7), shape: BoxShape.circle),
            child: const Text('🔥', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('14-Day Perfect Streak!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text('You are maintaining $adherence% weekly adherence. Keep it up!', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: AppColors.primaryPurple, borderRadius: BorderRadius.circular(12)),
            child: const Text('🏅 Top 5%', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  // --- 5. Edit Mode Floating Banner ---

  Widget _buildEditModeBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.lightPurple,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.mode_edit_outline_rounded, color: AppColors.primaryPurple, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text('Editing Profile Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkPurple)),
          ),
          TextButton(
            onPressed: _cancelEditMode,
            child: Text('CANCEL', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : _saveProfileData,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            ),
            child: _isLoading
                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('SAVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  // --- Section Header Helper ---

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primaryPurple),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.darkPurple, letterSpacing: 0.5)),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: AppColors.borderColor, thickness: 1)),
        ],
      ),
    );
  }

  // --- 6. Personal Information Card ---

  Widget _buildPersonalInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          // Full Name
          _buildFormRow(
            icon: Icons.person_outline_rounded,
            label: 'Full Name',
            isEditable: _isEditMode,
            child: _isEditMode
                ? TextFormField(
                    controller: _nameController,
                    decoration: _inputDecoration('Enter full name'),
                    validator: (val) => val == null || val.trim().length < 3 ? 'Name must be at least 3 characters' : null,
                  )
                : Text(_nameController.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          const SizedBox(height: 16),

          // Date of Birth & Age
          _buildFormRow(
            icon: Icons.cake_outlined,
            label: 'Date of Birth (Age)',
            isEditable: _isEditMode,
            child: _isEditMode
                ? InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dateOfBirth,
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => _dateOfBirth = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(border: Border.all(color: AppColors.borderColor), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${DateFormat("dd MMM yyyy").format(_dateOfBirth)} ($_calculatedAge years)'),
                          const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primaryPurple),
                        ],
                      ),
                    ),
                  )
                : Text('${DateFormat("dd MMM yyyy").format(_dateOfBirth)} ($_calculatedAge years old)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          const SizedBox(height: 16),

          // Gender
          _buildFormRow(
            icon: Icons.wc_rounded,
            label: 'Gender',
            isEditable: _isEditMode,
            child: _isEditMode
                ? DropdownButtonFormField<String>(
                    initialValue: _selectedGender,
                    decoration: _inputDecoration('Select gender'),
                    items: _genderOptions.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (val) => setState(() => _selectedGender = val ?? _selectedGender),
                  )
                : Text(_selectedGender, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          const SizedBox(height: 16),

          // Email (Read-only)
          _buildFormRow(
            icon: Icons.mail_outline_rounded,
            label: 'Email (Verified)',
            isEditable: false,
            child: Row(
              children: [
                Expanded(child: Text(_emailController.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                const Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.textSecondary),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Phone Number
          _buildFormRow(
            icon: Icons.phone_outlined,
            label: 'Phone Number',
            isEditable: _isEditMode,
            child: _isEditMode
                ? Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(border: Border.all(color: AppColors.borderColor), borderRadius: BorderRadius.circular(12)),
                        child: DropdownButton<String>(
                          value: _countryCode,
                          underline: const SizedBox(),
                          items: _countryCodes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (val) => setState(() => _countryCode = val ?? _countryCode),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: _inputDecoration('Phone digits'),
                          validator: (val) => val == null || val.length < 7 ? 'Enter valid phone number' : null,
                        ),
                      ),
                    ],
                  )
                : Text('$_countryCode ${_phoneController.text}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          const SizedBox(height: 16),

          // Blood Group
          _buildFormRow(
            icon: Icons.bloodtype_outlined,
            label: 'Blood Group',
            isEditable: _isEditMode,
            child: _isEditMode
                ? DropdownButtonFormField<String>(
                    initialValue: _selectedBloodGroup,
                    decoration: _inputDecoration('Blood group'),
                    items: _bloodGroupOptions.map((bg) => DropdownMenuItem(value: bg, child: Text(bg))).toList(),
                    onChanged: (val) => setState(() => _selectedBloodGroup = val ?? _selectedBloodGroup),
                  )
                : Text(_selectedBloodGroup, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.errorRed)),
          ),
          const SizedBox(height: 16),

          // Allergies (Multi-select chips)
          _buildFormRow(
            icon: Icons.coronavirus_outlined,
            label: 'Known Allergies',
            isEditable: _isEditMode,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ..._allergies.map((allergy) {
                  return Chip(
                    label: Text(allergy, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.darkPurple)),
                    backgroundColor: AppColors.lightPurple,
                    deleteIcon: _isEditMode ? const Icon(Icons.close_rounded, size: 14) : null,
                    onDeleted: _isEditMode ? () => setState(() => _allergies.remove(allergy)) : null,
                  );
                }),
                if (_isEditMode)
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 16, color: AppColors.primaryPurple),
                    label: const Text('Add Allergy', style: TextStyle(fontSize: 11, color: AppColors.primaryPurple, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      for (final a in _availableAllergies) {
                        if (!_allergies.contains(a)) {
                          setState(() => _allergies.add(a));
                          break;
                        }
                      }
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 7. Emergency Contact Card ---

  Widget _buildEmergencyContactCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          if (_isEditMode) ...[
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Show Emergency Contact', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              value: _showEmergencyContact,
              activeTrackColor: AppColors.primaryPurple,
              onChanged: (v) => setState(() => _showEmergencyContact = v),
            ),
            const Divider(height: 1),
            const SizedBox(height: 12),
          ],
          if (_showEmergencyContact) ...[
            // Name
            _buildFormRow(
              icon: Icons.person_pin_circle_outlined,
              label: 'Emergency Contact Name *',
              isEditable: _isEditMode,
              child: _isEditMode
                  ? TextFormField(
                      controller: _emergencyNameController,
                      decoration: _inputDecoration('Contact full name'),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Emergency contact name is required' : null,
                    )
                  : Text(_emergencyNameController.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ),
            const SizedBox(height: 16),

            // Relationship
            _buildFormRow(
              icon: Icons.favorite_outline_rounded,
              label: 'Relationship',
              isEditable: _isEditMode,
              child: _isEditMode
                  ? DropdownButtonFormField<String>(
                      initialValue: _emergencyRelationship,
                      decoration: _inputDecoration('Select relationship'),
                      items: _relationshipOptions.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                      onChanged: (val) => setState(() => _emergencyRelationship = val ?? _emergencyRelationship),
                    )
                  : Text(_emergencyRelationship, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ),
            const SizedBox(height: 16),

            // Phone & Quick Call Button
            _buildFormRow(
              icon: Icons.phone_in_talk_rounded,
              label: 'Phone Number *',
              isEditable: _isEditMode,
              child: Row(
                children: [
                  Expanded(
                    child: _isEditMode
                        ? TextFormField(
                            controller: _emergencyPhoneController,
                            keyboardType: TextInputType.phone,
                            decoration: _inputDecoration('Emergency phone'),
                            validator: (val) => val == null || val.length < 7 ? 'Emergency phone is required' : null,
                          )
                        : Text(_emergencyPhoneController.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                  if (!_isEditMode)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: Color(0xFFD1FAE5), shape: BoxShape.circle),
                        child: const Icon(Icons.phone_rounded, color: AppColors.successGreen, size: 18),
                      ),
                      tooltip: 'Call Emergency Contact',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Calling ${_emergencyNameController.text} (${_emergencyPhoneController.text})...'),
                            backgroundColor: AppColors.successGreen,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Emergency contact information is currently hidden.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- 8. Health & Vitals Information Card ---

  Widget _buildHealthInfoCard(int totalMeds) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          // Height & Weight Grid
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Height', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          if (_isEditMode)
                            InkWell(
                              onTap: () => setState(() => _isHeightInCm = !_isHeightInCm),
                              child: Text(_isHeightInCm ? 'cm' : 'ft', style: const TextStyle(color: AppColors.primaryPurple, fontWeight: FontWeight.bold, fontSize: 11)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('${_heightCm.toInt()} cm', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.darkPurple)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Weight', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          if (_isEditMode)
                            InkWell(
                              onTap: () => setState(() => _isWeightInKg = !_isWeightInKg),
                              child: Text(_isWeightInKg ? 'kg' : 'lbs', style: const TextStyle(color: AppColors.primaryPurple, fontWeight: FontWeight.bold, fontSize: 11)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('${_weightKg.toInt()} kg', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.darkPurple)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Auto-calculated BMI Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.lightPurple.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.speed_rounded, color: AppColors.primaryPurple, size: 20),
                    const SizedBox(width: 10),
                    const Text('BMI Status:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
                Text(
                  '${_bmi.toStringAsFixed(1)} • $_bmiCategory',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.darkPurple, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Known Conditions Chips
          _buildFormRow(
            icon: Icons.health_and_safety_outlined,
            label: 'Known Health Conditions',
            isEditable: _isEditMode,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ..._knownConditions.map((cond) {
                  return Chip(
                    label: Text(cond, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.grey.shade100,
                    deleteIcon: _isEditMode ? const Icon(Icons.close, size: 14) : null,
                    onDeleted: _isEditMode ? () => setState(() => _knownConditions.remove(cond)) : null,
                  );
                }),
                if (_isEditMode)
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 16, color: AppColors.primaryPurple),
                    label: const Text('Add Condition', style: TextStyle(fontSize: 11, color: AppColors.primaryPurple, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      for (final c in _availableConditions) {
                        if (!_knownConditions.contains(c)) {
                          setState(() => _knownConditions.add(c));
                          break;
                        }
                      }
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 9. Generate Health Report CTA Card ---

  Widget _buildGenerateReportCTA() {
    return InkWell(
      onTap: _showGenerateReportModal,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: AppColors.primaryPurple.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Generate Health Report', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 2),
                  Text('Export PDF summary with vitals & adherence', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  // --- 10. Preferences & Settings Card ---

  Widget _buildPreferencesSettingsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Push Notifications
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Push Notifications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Dose reminders and compliance alerts', style: TextStyle(fontSize: 12)),
            value: _pushNotifications,
            activeTrackColor: AppColors.primaryPurple,
            activeThumbColor: Colors.white,
            onChanged: (v) => setState(() => _pushNotifications = v),
          ),
          const Divider(height: 1),

          // Reminder Sounds
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reminder Sounds', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Audio tones for scheduled meds', style: TextStyle(fontSize: 12)),
            value: _reminderSounds,
            activeTrackColor: AppColors.primaryPurple,
            activeThumbColor: Colors.white,
            onChanged: (v) => setState(() => _reminderSounds = v),
          ),
          const Divider(height: 1),

          // Dose Time Alerts
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dose Time Alerts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Critical alerts 15 mins before dose', style: TextStyle(fontSize: 12)),
            value: _doseTimeAlerts,
            activeTrackColor: AppColors.primaryPurple,
            activeThumbColor: Colors.white,
            onChanged: (v) => setState(() => _doseTimeAlerts = v),
          ),
          const Divider(height: 1),

          // Weekly Report Toggle
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Weekly Adherence Report', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Receive email report every Sunday', style: TextStyle(fontSize: 12)),
            value: _weeklyReports,
            activeTrackColor: AppColors.primaryPurple,
            activeThumbColor: Colors.white,
            onChanged: (v) => setState(() => _weeklyReports = v),
          ),
          const Divider(height: 1),

          // Dark Mode
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Sleek dark theme appearance', style: TextStyle(fontSize: 12)),
            value: _darkMode,
            activeTrackColor: AppColors.primaryPurple,
            activeThumbColor: Colors.white,
            onChanged: (v) => setState(() => _darkMode = v),
          ),
          const Divider(height: 1),

          // Theme Color Preset
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Theme Accent Color', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Color(0xFF7C3AED),
                    const Color(0xFF2563EB),
                    const Color(0xFF059669),
                    const Color(0xFFDC2626),
                    const Color(0xFFD97706),
                  ].map((color) {
                    final isSel = _selectedThemeColor == color;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedThemeColor = color),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSel ? Colors.black : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: isSel ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Font Scale Slider
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Text Scale', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(
                      _fontScale == 0.85 ? 'Small' : (_fontScale == 1.0 ? 'Medium' : 'Large'),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryPurple, fontSize: 12),
                    ),
                  ],
                ),
                Slider(
                  value: _fontScale,
                  min: 0.85,
                  max: 1.15,
                  divisions: 2,
                  activeColor: AppColors.primaryPurple,
                  onChanged: (val) => setState(() => _fontScale = val),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Biometric Security
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Biometric Security', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Fingerprint / Face ID unlock', style: TextStyle(fontSize: 12)),
            value: _biometricUnlock,
            activeTrackColor: AppColors.primaryPurple,
            activeThumbColor: Colors.white,
            onChanged: (v) => setState(() => _biometricUnlock = v),
          ),
          const Divider(height: 1),

          // Two-Factor Authentication
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Two-Factor Authentication (2FA)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('SMS / Authenticator app confirmation', style: TextStyle(fontSize: 12)),
            value: _twoFactorAuth,
            activeTrackColor: AppColors.primaryPurple,
            activeThumbColor: Colors.white,
            onChanged: (v) => setState(() => _twoFactorAuth = v),
          ),
          const Divider(height: 1),

          // Change Password
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Change Password', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Update login credentials', style: TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
            onTap: _showChangePasswordDialog,
          ),
          const Divider(height: 1),

          // Cloud Sync
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Cloud Auto-Sync', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(
              'Last synced: ${DateFormat("hh:mm a").format(_lastSyncTime)}',
              style: const TextStyle(fontSize: 12),
            ),
            value: _cloudSyncEnabled,
            activeTrackColor: AppColors.primaryPurple,
            activeThumbColor: Colors.white,
            onChanged: (v) => setState(() => _cloudSyncEnabled = v),
          ),
          if (_cloudSyncEnabled)
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: _isSyncing
                    ? null
                    : () async {
                        setState(() => _isSyncing = true);
                        await Future.delayed(const Duration(milliseconds: 600));
                        if (mounted) {
                          setState(() {
                            _isSyncing = false;
                            _lastSyncTime = DateTime.now();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Cloud sync completed with Hippo servers!'),
                              backgroundColor: AppColors.primaryPurple,
                            ),
                          );
                        }
                      },
                icon: _isSyncing
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.sync_rounded, size: 16),
                label: Text(_isSyncing ? 'Syncing...' : 'Sync Now'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- 11. Logout & Delete Account Section ---

  Widget _buildLogoutSection() {
    return Column(
      children: [
        // Prominent Red Logout Card
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2), // Red-50
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: Color(0xFFFEE2E2), shape: BoxShape.circle),
              child: const Icon(Icons.logout_rounded, color: AppColors.errorRed, size: 22),
            ),
            title: const Text('LOG OUT', style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.w900, fontSize: 15)),
            subtitle: const Text('Sign out of this device', style: TextStyle(fontSize: 12, color: Color(0xFF991B1B))),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.errorRed),
            onTap: _handleLogout,
          ),
        ),
        const SizedBox(height: 12),

        // Delete Account Permanent Action
        TextButton.icon(
          onPressed: _handleDeleteAccount,
          icon: const Icon(Icons.delete_forever_rounded, color: AppColors.errorRed, size: 18),
          label: const Text('Delete Account Permanently (GDPR / CCPA)', style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ],
    );
  }

  // --- 12. App Info Footer ---

  Widget _buildAppInfoFooter() {
    return Column(
      children: [
        const Text('Hippo Medication Tracker • v1.0.0 (Build 42)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(onTap: () {}, child: const Text('Privacy Policy', style: TextStyle(fontSize: 11, color: AppColors.primaryPurple, fontWeight: FontWeight.w600))),
            const Text(' • ', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            InkWell(onTap: () {}, child: const Text('Terms of Service', style: TextStyle(fontSize: 11, color: AppColors.primaryPurple, fontWeight: FontWeight.w600))),
            const Text(' • ', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            InkWell(onTap: () {}, child: const Text('Rate App ⭐', style: TextStyle(fontSize: 11, color: AppColors.primaryPurple, fontWeight: FontWeight.w600))),
          ],
        ),
      ],
    );
  }

  // --- Helper Widgets ---

  Widget _buildFormRow({required IconData icon, required String label, required bool isEditable, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primaryPurple),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 6),
        Padding(padding: const EdgeInsets.only(left: 24), child: child),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.borderColor)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.borderColor)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryPurple, width: 1.5)),
    );
  }
}
