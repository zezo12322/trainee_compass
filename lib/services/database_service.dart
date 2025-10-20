import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit_model.dart';
import '../models/user_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _habitsBoxName = 'habits';
  static const String _userBoxName = 'user';

  // الحصول على Box للعادات
  Box<Habit> get _habitsBox => Hive.box<Habit>(_habitsBoxName);

  // الحصول على Box للمستخدم
  Box<UserProfile> get _userBox => Hive.box<UserProfile>(_userBoxName);

  // تهيئة Hive
  static Future<void> initHive() async {
    await Hive.initFlutter();
    Hive.registerAdapter(HabitAdapter());
    Hive.registerAdapter(UserProfileAdapter());
    await Hive.openBox<Habit>(_habitsBoxName);
    await Hive.openBox<UserProfile>(_userBoxName);
  }

  // ===== عمليات العادات (Habits) =====

  // إضافة عادة جديدة
  Future<void> addHabit(Habit habit, String userId) async {
    try {
      // حفظ في Hive محلياً
      await _habitsBox.put(habit.id, habit);

      // حفظ في Firestore
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .doc(habit.id)
          .set(habit.toMap());
    } catch (e) {
      throw 'خطأ في إضافة العادة: ${e.toString()}';
    }
  }

  // تحديث عادة موجودة
  Future<void> updateHabit(Habit habit, String userId) async {
    try {
      // تحديث في Hive
      await _habitsBox.put(habit.id, habit);

      // تحديث في Firestore
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .doc(habit.id)
          .update(habit.toMap());
    } catch (e) {
      throw 'خطأ في تحديث العادة: ${e.toString()}';
    }
  }

  // حذف عادة
  Future<void> deleteHabit(String habitId, String userId) async {
    try {
      // حذف من Hive
      await _habitsBox.delete(habitId);

      // حذف من Firestore
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .doc(habitId)
          .delete();
    } catch (e) {
      throw 'خطأ في حذف العادة: ${e.toString()}';
    }
  }

  // الحصول على جميع العادات محلياً
  List<Habit> getAllHabits() {
    return _habitsBox.values.toList();
  }

  // الحصول على عادة واحدة
  Habit? getHabit(String habitId) {
    return _habitsBox.get(habitId);
  }

  // الحصول على العادة النشطة
  Habit? getActiveHabit() {
    try {
      return _habitsBox.values.firstWhere((habit) => habit.isActive);
    } catch (e) {
      return null;
    }
  }

  // مزامنة العادات من Firebase
  Future<void> syncHabitsFromFirebase(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .get();

      for (var doc in snapshot.docs) {
        final habit = Habit.fromMap(doc.data());
        await _habitsBox.put(habit.id, habit);
      }
    } catch (e) {
      throw 'خطأ في مزامنة العادات: ${e.toString()}';
    }
  }

  // تسجيل إنجاز العادة
  Future<void> markHabitCompleted(String habitId, String userId) async {
    try {
      final habit = _habitsBox.get(habitId);
      if (habit == null) throw 'العادة غير موجودة';

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // التحقق من عدم التسجيل المزدوج لنفس اليوم
      if (habit.isCompletedToday()) {
        throw 'تم تسجيل الإنجاز لهذا اليوم بالفعل';
      }

      // إضافة تاريخ اليوم للإنجازات
      habit.completionDates.add(today);
      habit.lastCompletedDate = today;
      habit.totalCompletions++;

      // حساب السلسلة (Streak)
      habit.currentStreak = _calculateStreak(habit.completionDates);
      if (habit.currentStreak > habit.longestStreak) {
        habit.longestStreak = habit.currentStreak;
      }

      // حفظ التحديثات
      await updateHabit(habit, userId);
    } catch (e) {
      throw 'خطأ في تسجيل الإنجاز: ${e.toString()}';
    }
  }

  // إلغاء إنجاز اليوم
  Future<void> unmarkHabitCompleted(String habitId, String userId) async {
    try {
      final habit = _habitsBox.get(habitId);
      if (habit == null) throw 'العادة غير موجودة';

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // إزالة تاريخ اليوم
      habit.completionDates.removeWhere(
        (date) =>
            date.year == today.year &&
            date.month == today.month &&
            date.day == today.day,
      );

      habit.totalCompletions = habit.completionDates.length;

      // إعادة حساب السلسلة
      habit.currentStreak = _calculateStreak(habit.completionDates);

      // حفظ التحديثات
      await updateHabit(habit, userId);
    } catch (e) {
      throw 'خطأ في إلغاء الإنجاز: ${e.toString()}';
    }
  }

  // حساب السلسلة (Streak)
  int _calculateStreak(List<DateTime> completionDates) {
    if (completionDates.isEmpty) return 0;

    // ترتيب التواريخ تنازلياً
    final sortedDates = completionDates.toList()
      ..sort((a, b) => b.compareTo(a));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    // التحقق من وجود إنجاز اليوم أو البارحة
    final lastDate = DateTime(
      sortedDates.first.year,
      sortedDates.first.month,
      sortedDates.first.day,
    );

    if (lastDate != today && lastDate != yesterday) {
      return 0; // السلسلة مقطوعة
    }

    // حساب عدد الأيام المتتالية
    int streak = 0;
    DateTime expectedDate = today;

    for (var date in sortedDates) {
      final normalizedDate = DateTime(date.year, date.month, date.day);

      if (normalizedDate == expectedDate) {
        streak++;
        expectedDate = expectedDate.subtract(const Duration(days: 1));
      } else if (normalizedDate == expectedDate.add(const Duration(days: 1))) {
        // تجاهل إذا كان هناك يومين في نفس اليوم (خطأ)
        continue;
      } else {
        break; // انقطاع في السلسلة
      }
    }

    return streak;
  }

  // ===== عمليات المستخدم (User Profile) =====

  // حفظ ملف المستخدم محلياً
  Future<void> saveUserProfile(UserProfile userProfile) async {
    try {
      await _userBox.put('current_user', userProfile);
    } catch (e) {
      throw 'خطأ في حفظ ملف المستخدم: ${e.toString()}';
    }
  }

  // الحصول على ملف المستخدم محلياً
  UserProfile? getUserProfile() {
    return _userBox.get('current_user');
  }

  // تحديث ملف المستخدم في Firebase
  Future<void> updateUserProfile(UserProfile userProfile) async {
    try {
      // حفظ محلياً
      await saveUserProfile(userProfile);

      // حفظ في Firebase
      await _firestore
          .collection('users')
          .doc(userProfile.uid)
          .update(userProfile.toMap());
    } catch (e) {
      throw 'خطأ في تحديث ملف المستخدم: ${e.toString()}';
    }
  }

  // مزامنة ملف المستخدم من Firebase
  Future<void> syncUserProfileFromFirebase(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        final userProfile = UserProfile.fromMap(doc.data()!);
        await saveUserProfile(userProfile);
      }
    } catch (e) {
      throw 'خطأ في مزامنة ملف المستخدم: ${e.toString()}';
    }
  }

  // مسح جميع البيانات المحلية
  Future<void> clearLocalData() async {
    try {
      await _habitsBox.clear();
      await _userBox.clear();
    } catch (e) {
      throw 'خطأ في مسح البيانات المحلية: ${e.toString()}';
    }
  }

  // Stream للاستماع للتغييرات في العادات
  Stream<QuerySnapshot> getHabitsStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('habits')
        .snapshots();
  }
}
