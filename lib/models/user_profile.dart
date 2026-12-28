import 'package:material_ui/material_ui.dart';

class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.nickname,
    required this.email,
    required this.initials,
    this.uid,
    this.photoUrl,
    this.isSignedIn = false,
    this.isGoogleAccount = false,
    this.hasSeenOnboarding = false,
    this.seenTours = const {},
    this.currencyCode = 'IDR',
    this.monthlyBudget = 0,
    this.budgetAlert80 = true,
    this.notificationsEnabled = true,
    this.soundAndVibrate = true,
    this.dailySummaryTime = '07:30',
    this.themeMode = ThemeMode.light,
    this.lastBackupAt,
  });

  final String fullName;
  final String nickname;
  final String email;
  final String initials;
  final String? uid;
  final String? photoUrl;
  final bool isSignedIn;
  final bool isGoogleAccount;
  final bool hasSeenOnboarding;
  final Set<String> seenTours;
  final String currencyCode;

  bool get hasSeenTour => seenTours.contains('beranda');
  final int monthlyBudget;
  final bool budgetAlert80;
  final bool notificationsEnabled;
  final bool soundAndVibrate;
  final String dailySummaryTime;
  final ThemeMode themeMode;
  final DateTime? lastBackupAt;

  String get currencyLabel {
    switch (currencyCode) {
      case 'USD':
        return 'USD (\$)';
      case 'SGD':
        return 'SGD (S\$)';
      default:
        return 'IDR (Rp)';
    }
  }

  String get themeLabel {
    switch (themeMode) {
      case ThemeMode.dark:
        return 'Gelap';
      case ThemeMode.system:
        return 'Sistem';
      default:
        return 'Terang';
    }
  }

  UserProfile copyWith({
    String? fullName,
    String? nickname,
    String? email,
    String? initials,
    String? uid,
    String? photoUrl,
    bool? isSignedIn,
    bool? isGoogleAccount,
    bool? hasSeenOnboarding,
    Set<String>? seenTours,
    String? currencyCode,
    int? monthlyBudget,
    bool? budgetAlert80,
    bool? notificationsEnabled,
    bool? soundAndVibrate,
    String? dailySummaryTime,
    ThemeMode? themeMode,
    DateTime? lastBackupAt,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      nickname: nickname ?? this.nickname,
      email: email ?? this.email,
      initials: initials ?? this.initials,
      uid: uid ?? this.uid,
      photoUrl: photoUrl ?? this.photoUrl,
      isSignedIn: isSignedIn ?? this.isSignedIn,
      isGoogleAccount: isGoogleAccount ?? this.isGoogleAccount,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      seenTours: seenTours ?? this.seenTours,
      currencyCode: currencyCode ?? this.currencyCode,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      budgetAlert80: budgetAlert80 ?? this.budgetAlert80,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundAndVibrate: soundAndVibrate ?? this.soundAndVibrate,
      dailySummaryTime: dailySummaryTime ?? this.dailySummaryTime,
      themeMode: themeMode ?? this.themeMode,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'nickname': nickname,
        'email': email,
        'initials': initials,
        'uid': uid,
        'photoUrl': photoUrl,
        'isSignedIn': isSignedIn,
        'isGoogleAccount': isGoogleAccount,
        'hasSeenOnboarding': hasSeenOnboarding,
        'seenTours': seenTours.toList(),
        'currencyCode': currencyCode,
        'monthlyBudget': monthlyBudget,
        'budgetAlert80': budgetAlert80,
        'notificationsEnabled': notificationsEnabled,
        'soundAndVibrate': soundAndVibrate,
        'dailySummaryTime': dailySummaryTime,
        'themeMode': themeMode.name,
        'lastBackupAt': lastBackupAt?.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final themeStr = json['themeMode'] as String? ?? 'light';
    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == themeStr,
      orElse: () => ThemeMode.light,
    );
    return UserProfile(
      fullName: json['fullName'] as String? ?? 'Pengguna Ordina',
      nickname: json['nickname'] as String? ?? 'Kamu',
      email: json['email'] as String? ?? 'Belum masuk akun',
      initials: json['initials'] as String? ?? 'OR',
      uid: json['uid'] as String?,
      photoUrl: json['photoUrl'] as String?,
      isSignedIn: json['isSignedIn'] as bool? ?? false,
      isGoogleAccount: json['isGoogleAccount'] as bool? ?? false,
      hasSeenOnboarding: json['hasSeenOnboarding'] as bool? ?? false,
      seenTours: (json['seenTours'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {},
      currencyCode: json['currencyCode'] as String? ?? 'IDR',
      monthlyBudget: (json['monthlyBudget'] as num?)?.toInt() ?? 0,
      budgetAlert80: json['budgetAlert80'] as bool? ?? true,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      soundAndVibrate: json['soundAndVibrate'] as bool? ?? true,
      dailySummaryTime: json['dailySummaryTime'] as String? ?? '07:30',
      themeMode: themeMode,
      lastBackupAt: json['lastBackupAt'] != null
          ? DateTime.tryParse(json['lastBackupAt'] as String)
          : null,
    );
  }
}
