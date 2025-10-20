import 'package:hive/hive.dart';

part 'habit_model.g.dart';

@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String motivation; // جملة "لماذا" - السبب الحقيقي للعادة

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime? lastCompletedDate;

  @HiveField(5)
  int currentStreak;

  @HiveField(6)
  int longestStreak;

  @HiveField(7)
  int totalCompletions;

  @HiveField(8)
  List<DateTime> completionDates;

  @HiveField(9)
  String? icon;

  @HiveField(10)
  String? color;

  @HiveField(11)
  bool isActive;

  Habit({
    required this.id,
    required this.name,
    required this.motivation,
    required this.createdAt,
    this.lastCompletedDate,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalCompletions = 0,
    List<DateTime>? completionDates,
    this.icon,
    this.color,
    this.isActive = true,
  }) : completionDates = completionDates ?? [];

  // تحويل إلى Map لـ Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'motivation': motivation,
      'createdAt': createdAt.toIso8601String(),
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'totalCompletions': totalCompletions,
      'completionDates': completionDates
          .map((date) => date.toIso8601String())
          .toList(),
      'icon': icon,
      'color': color,
      'isActive': isActive,
    };
  }

  // إنشاء من Map من Firebase
  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      motivation: map['motivation'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      lastCompletedDate: map['lastCompletedDate'] != null
          ? DateTime.parse(map['lastCompletedDate'])
          : null,
      currentStreak: map['currentStreak'] ?? 0,
      longestStreak: map['longestStreak'] ?? 0,
      totalCompletions: map['totalCompletions'] ?? 0,
      completionDates:
          (map['completionDates'] as List<dynamic>?)
              ?.map((date) => DateTime.parse(date as String))
              .toList() ??
          [],
      icon: map['icon'],
      color: map['color'],
      isActive: map['isActive'] ?? true,
    );
  }

  // نسخ مع تغييرات
  Habit copyWith({
    String? id,
    String? name,
    String? motivation,
    DateTime? createdAt,
    DateTime? lastCompletedDate,
    int? currentStreak,
    int? longestStreak,
    int? totalCompletions,
    List<DateTime>? completionDates,
    String? icon,
    String? color,
    bool? isActive,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      motivation: motivation ?? this.motivation,
      createdAt: createdAt ?? this.createdAt,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalCompletions: totalCompletions ?? this.totalCompletions,
      completionDates: completionDates ?? this.completionDates,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isActive: isActive ?? this.isActive,
    );
  }

  // التحقق هل تم الإنجاز اليوم
  bool isCompletedToday() {
    if (completionDates.isEmpty) return false;
    final today = DateTime.now();
    return completionDates.any(
      (date) =>
          date.year == today.year &&
          date.month == today.month &&
          date.day == today.day,
    );
  }

  // الحصول على عدد الإنجازات في الشهر الحالي
  int getCompletionsThisMonth() {
    final now = DateTime.now();
    return completionDates
        .where((date) => date.year == now.year && date.month == now.month)
        .length;
  }

  // الحصول على عدد الإنجازات في الأسبوع الحالي
  int getCompletionsThisWeek() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    return completionDates
        .where(
          (date) =>
              date.isAfter(weekStart) &&
              date.isBefore(now.add(const Duration(days: 1))),
        )
        .length;
  }
}
