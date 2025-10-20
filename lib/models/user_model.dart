import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 1)
class UserProfile extends HiveObject {
  @HiveField(0)
  String uid;

  @HiveField(1)
  String email;

  @HiveField(2)
  String? displayName;

  @HiveField(3)
  String? photoUrl;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  DateTime? lastActiveAt;

  @HiveField(6)
  bool hasCompletedOnboarding;

  @HiveField(7)
  String? currentHabitId;

  @HiveField(8)
  int totalDaysActive;

  @HiveField(9)
  Map<String, dynamic>? preferences;

  UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.createdAt,
    this.lastActiveAt,
    this.hasCompletedOnboarding = false,
    this.currentHabitId,
    this.totalDaysActive = 0,
    this.preferences,
  });

  // تحويل إلى Map لـ Firebase
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
      'lastActiveAt': lastActiveAt?.toIso8601String(),
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'currentHabitId': currentHabitId,
      'totalDaysActive': totalDaysActive,
      'preferences': preferences,
    };
  }

  // إنشاء من Map من Firebase
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'],
      photoUrl: map['photoUrl'],
      createdAt: DateTime.parse(map['createdAt']),
      lastActiveAt: map['lastActiveAt'] != null
          ? DateTime.parse(map['lastActiveAt'])
          : null,
      hasCompletedOnboarding: map['hasCompletedOnboarding'] ?? false,
      currentHabitId: map['currentHabitId'],
      totalDaysActive: map['totalDaysActive'] ?? 0,
      preferences: map['preferences'] != null
          ? Map<String, dynamic>.from(map['preferences'])
          : null,
    );
  }

  // نسخ مع تغييرات
  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? lastActiveAt,
    bool? hasCompletedOnboarding,
    String? currentHabitId,
    int? totalDaysActive,
    Map<String, dynamic>? preferences,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      currentHabitId: currentHabitId ?? this.currentHabitId,
      totalDaysActive: totalDaysActive ?? this.totalDaysActive,
      preferences: preferences ?? this.preferences,
    );
  }
}
