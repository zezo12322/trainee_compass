import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static const String _oneSignalAppId =
      'YOUR_ONESIGNAL_APP_ID'; // يجب استبداله بالـ App ID الفعلي

  // تهيئة OneSignal
  static Future<void> initialize() async {
    try {
      // تهيئة OneSignal
      OneSignal.initialize(_oneSignalAppId);

      // طلب إذن الإشعارات
      await OneSignal.Notifications.requestPermission(true);

      // الاستماع لأحداث الإشعارات
      OneSignal.Notifications.addClickListener(_handleNotificationClick);
      OneSignal.Notifications.addForegroundWillDisplayListener(
        _handleNotificationReceived,
      );

      if (kDebugMode) {
        print('✅ تم تهيئة OneSignal بنجاح');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ خطأ في تهيئة OneSignal: $e');
      }
    }
  }

  // معالجة النقر على الإشعار
  static void _handleNotificationClick(OSNotificationClickEvent event) {
    if (kDebugMode) {
      print('🔔 تم النقر على إشعار: ${event.notification.title}');
    }

    // يمكن إضافة منطق للتنقل بناءً على بيانات الإشعار
    final data = event.notification.additionalData;
    if (data != null && data.containsKey('screen')) {
      // التنقل إلى الشاشة المحددة
      // Navigator.pushNamed(context, data['screen']);
    }
  }

  // معالجة استلام الإشعار في المقدمة
  static void _handleNotificationReceived(
    OSNotificationWillDisplayEvent event,
  ) {
    if (kDebugMode) {
      print('📬 تم استلام إشعار: ${event.notification.title}');
    }

    // عرض الإشعار حتى في المقدمة
    event.notification.display();
  }

  // تعيين معرف المستخدم الخارجي
  static Future<void> setExternalUserId(String userId) async {
    try {
      await OneSignal.login(userId);
      if (kDebugMode) {
        print('✅ تم تعيين معرف المستخدم: $userId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ خطأ في تعيين معرف المستخدم: $e');
      }
    }
  }

  // إزالة معرف المستخدم
  static Future<void> removeExternalUserId() async {
    try {
      await OneSignal.logout();
      if (kDebugMode) {
        print('✅ تم إزالة معرف المستخدم');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ خطأ في إزالة معرف المستخدم: $e');
      }
    }
  }

  // تعيين Tags للمستخدم
  static Future<void> setUserTags(Map<String, String> tags) async {
    try {
      OneSignal.User.addTags(tags);
      if (kDebugMode) {
        print('✅ تم تعيين Tags: $tags');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ خطأ في تعيين Tags: $e');
      }
    }
  }

  // ===== إشعارات مخصصة للتطبيق =====

  // إشعار تذكير قياسي
  static Future<void> scheduleReminderNotification({
    required String habitName,
    required int hour,
    required int minute,
  }) async {
    // ملاحظة: OneSignal يدعم الجدولة من لوحة التحكم أو عبر API
    // هنا نقوم بتسجيل Tag لتفعيل الإشعار من السيرفر
    await setUserTags({
      'habit_name': habitName,
      'reminder_hour': hour.toString(),
      'reminder_minute': minute.toString(),
      'notification_type': 'reminder',
    });
  }

  // إشعار تحفيزي (عند اقتراب نهاية اليوم)
  static Future<void> scheduleMotivationalNotification({
    required String habitName,
    required String motivation,
    required int currentStreak,
  }) async {
    await setUserTags({
      'habit_name': habitName,
      'motivation': motivation,
      'current_streak': currentStreak.toString(),
      'notification_type': 'motivational',
    });
  }

  // إشعار تهنئة (بعد إتمام العادة)
  static Future<void> sendCongratulationsNotification({
    required String habitName,
    required int newStreak,
  }) async {
    await setUserTags({
      'habit_name': habitName,
      'new_streak': newStreak.toString(),
      'notification_type': 'congratulations',
      'last_completion': DateTime.now().toIso8601String(),
    });
  }

  // إشعار تحذيري (السلسلة على وشك الانقطاع)
  static Future<void> scheduleStreakWarningNotification({
    required String habitName,
    required String motivation,
    required int currentStreak,
    required int hour, // الساعة التي سيتم إرسال الإشعار فيها
  }) async {
    await setUserTags({
      'habit_name': habitName,
      'motivation': motivation,
      'current_streak': currentStreak.toString(),
      'notification_type': 'streak_warning',
      'warning_hour': hour.toString(),
    });
  }

  // إشعار إنجاز معلم (Milestone)
  static Future<void> sendMilestoneNotification({
    required String habitName,
    required int milestone, // 7, 30, 100 أيام مثلاً
  }) async {
    await setUserTags({
      'habit_name': habitName,
      'milestone': milestone.toString(),
      'notification_type': 'milestone',
      'milestone_reached': DateTime.now().toIso8601String(),
    });
  }

  // تفعيل/تعطيل الإشعارات
  static Future<void> setNotificationsEnabled(bool enabled) async {
    try {
      // OneSignal.Notifications.requestPermission(enabled);
      await setUserTags({'notifications_enabled': enabled.toString()});
      if (kDebugMode) {
        print('✅ تم ${enabled ? "تفعيل" : "تعطيل"} الإشعارات');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ خطأ في تغيير حالة الإشعارات: $e');
      }
    }
  }

  // الحصول على حالة إذن الإشعارات
  static Future<bool> getNotificationPermissionStatus() async {
    try {
      final permission = await OneSignal.Notifications.permission;
      return permission;
    } catch (e) {
      if (kDebugMode) {
        print('❌ خطأ في الحصول على حالة الإذن: $e');
      }
      return false;
    }
  }

  // مسح جميع الإشعارات
  static Future<void> clearAllNotifications() async {
    try {
      OneSignal.Notifications.clearAll();
      if (kDebugMode) {
        print('✅ تم مسح جميع الإشعارات');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ خطأ في مسح الإشعارات: $e');
      }
    }
  }
}

// ===== نصوص الإشعارات المقترحة =====
class NotificationMessages {
  // إشعارات التذكير
  static const List<String> reminderMessages = [
    'حان وقت عادتك 🎯',
    'لا تنسَ عادتك اليوم! ⏰',
    'وقت بناء المستقبل 💪',
    'خطوة صغيرة اليوم، قفزة كبيرة غداً 🚀',
  ];

  // إشعارات تحفيزية
  static List<String> getMotivationalMessages(String motivation) => [
    'لا تكسر السلسلة! تذكر أنك تفعل هذا لأنك تريد: $motivation 🔥',
    'أنت على بُعد دقائق فقط من يوم ناجح آخر! $motivation ⭐',
    'السلسلة الخاصة بك ثمينة جداً، لا تدعها تنقطع! $motivation 💎',
    'تذكّر لماذا بدأت: $motivation. استمر! 🎯',
  ];

  // إشعارات التهنئة
  static List<String> getCongratulationsMessages(int streak) {
    if (streak == 1) {
      return [
        'رائع! أول يوم تم بنجاح! 🎉',
        'خطوة أولى ممتازة! استمر! ⭐',
        'بداية رائعة! غداً سيكون أفضل! 💪',
      ];
    } else if (streak < 7) {
      return [
        'ممتاز! $streak أيام متتالية! 🔥',
        'أنت تبني عادة حقيقية! $streak أيام! 💪',
        'استمر على هذا المنوال! $streak أيام رائعة! ⭐',
      ];
    } else if (streak < 30) {
      return [
        'لا يُصدق! $streak يوماً متتالياً! 🏆',
        'أنت بطل حقيقي! $streak يوماً! 👑',
        'العادة بدأت تتشكل! $streak يوماً مذهلاً! 🌟',
      ];
    } else {
      return [
        'أسطوري! $streak يوماً! أنت ملهم! 👑🔥',
        'إنجاز عظيم! $streak يوماً من الالتزام! 🏆⭐',
        'أنت قدوة للجميع! $streak يوماً! 💎🚀',
      ];
    }
  }

  // إشعارات المعالم
  static String getMilestoneMessage(int milestone) {
    switch (milestone) {
      case 7:
        return '🎉 أسبوع كامل! أنت رائع! استمر!';
      case 14:
        return '⭐ أسبوعان! العادة بدأت تتشكل!';
      case 30:
        return '🏆 شهر كامل! إنجاز لا يُصدق!';
      case 50:
        return '👑 50 يوماً! أنت أسطورة!';
      case 100:
        return '💎 100 يوم! أنت ملهم للجميع!';
      default:
        return '🔥 $milestone يوماً! استمر في التألق!';
    }
  }
}
