# دليل المطور السريع - بوصلة المتدرب

## 🚀 البدء السريع

```bash
# 1. استنسخ المشروع
git clone <repository-url>
cd trainee_compass

# 2. تثبيت المكتبات
flutter pub get

# 3. إنشاء الملفات المولدة
flutter pub run build_runner build --delete-conflicting-outputs

# 4. تشغيل التطبيق
flutter run
```

## 📂 هيكل المشروع

```
lib/
├── main.dart                    # نقطة الدخول
├── models/                      # نماذج البيانات
│   ├── habit_model.dart         # نموذج العادة (Hive)
│   └── user_model.dart          # نموذج المستخدم (Hive)
├── screens/                     # جميع الشاشات
│   ├── auth/                    # المصادقة
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   └── signup_screen.dart
│   ├── onboarding/              # الإعداد الأولي
│   ├── dashboard/               # الشاشة الرئيسية
│   └── stats/                   # الإحصائيات
├── widgets/                     # مكونات مخصصة
│   ├── custom_button.dart
│   └── custom_text_field.dart
├── services/                    # الخدمات
│   ├── auth_service.dart        # Firebase Auth
│   ├── database_service.dart    # Firestore + Hive
│   └── notification_service.dart # OneSignal
├── theme/                       # الثيمات
│   └── app_theme.dart
└── utils/                       # وظائف مساعدة
```

## 🔑 الملفات الحساسة (لا ترفعها على Git!)

- `android/app/google-services.json` (Firebase Android)
- `ios/Runner/GoogleService-Info.plist` (Firebase iOS)
- أي ملف يحتوي على API Keys

## 🎨 نظام الألوان

```dart
primaryColor = #6C63FF    // بنفسجي مميز
secondaryColor = #00D9A5  // أخضر للنجاح
accentColor = #FF6B9D     // وردي للتحفيز
warningColor = #FFB800    // برتقالي للتحذير
```

## 📱 الشاشات الأساسية

### 1. SplashScreen
- التحقق من حالة المصادقة
- التوجيه إلى الشاشة المناسبة

### 2. LoginScreen
- تسجيل دخول Email/Password
- تسجيل دخول Google
- استعادة كلمة المرور

### 3. OnboardingScreen
- أسئلة تحفيزية
- حفظ "جملة لماذا"
- إعداد العادة الأولى

### 4. DashboardScreen
- عرض العادة النشطة
- زر "أنجزت اليوم"
- عرض الـ Streak
- عرض جملة الدافع

### 5. StatsScreen
- تقويم الإنجازات
- أطول Streak
- إحصائيات تفصيلية

## 🔧 الخدمات الرئيسية

### AuthService
```dart
// تسجيل دخول
await authService.signInWithEmail(email: '...', password: '...');

// تسجيل دخول Google
await authService.signInWithGoogle();

// تسجيل خروج
await authService.signOut();
```

### DatabaseService
```dart
// إضافة عادة
await dbService.addHabit(habit, userId);

// تحديث عادة
await dbService.updateHabit(habit, userId);

// تسجيل إنجاز
await dbService.markHabitCompleted(habitId, userId);

// الحصول على العادة النشطة
final habit = dbService.getActiveHabit();
```

### NotificationService
```dart
// تهيئة OneSignal
await NotificationService.initialize();

// تعيين معرف المستخدم
await NotificationService.setExternalUserId(userId);

// جدولة إشعار تذكير
await NotificationService.scheduleReminderNotification(
  habitName: 'القراءة',
  hour: 20,
  minute: 0,
);
```

## 🎯 أهم النقاط في التطوير

### 1. الـ "لماذا" (Motivation)
- يُخزن في `Habit.motivation`
- **يجب** أن يظهر في Dashboard
- يُستخدم في الإشعارات التحفيزية

### 2. الـ Streak
- يُحسب تلقائياً في `DatabaseService._calculateStreak()`
- يُحدث عند كل إنجاز
- يُعرض بشكل بارز في Dashboard

### 3. Haptic Feedback
عند الضغط على "أنجزت اليوم":
```dart
import 'package:vibration/vibration.dart';

await Vibration.vibrate(duration: 100);
```

### 4. Animations
استخدم `flutter_animate`:
```dart
child.animate()
  .fadeIn(duration: 300.ms)
  .scale(delay: 100.ms);
```

## 🔔 نظام الإشعارات

### 3 أنواع رئيسية:

1. **Reminder (التذكير)**
   - يُرسل في الوقت المحدد
   - "حان وقت عادتك: [الاسم]"

2. **Motivational (التحفيز)**
   - يُرسل قبل نهاية اليوم
   - يتضمن "جملة لماذا"
   - "لا تكسر السلسلة!"

3. **Congratulatory (التهنئة)**
   - يُرسل فور الإنجاز
   - يختلف حسب الـ Streak
   - "رائع! X أيام متتالية!"

## 📊 قاعدة البيانات

### Firebase Firestore Structure:
```
users/
  {userId}/
    - email
    - displayName
    - hasCompletedOnboarding
    - currentHabitId
    habits/
      {habitId}/
        - name
        - motivation
        - currentStreak
        - completionDates[]
```

### Hive (Local):
- `habits` box → تخزين العادات
- `user` box → تخزين ملف المستخدم
- مزامنة تلقائية مع Firestore

## 🧪 الاختبار

```bash
# اختبارات الوحدة
flutter test

# اختبار على جهاز حقيقي
flutter run --release

# بناء APK
flutter build apk --release
```

## 📝 TODO قبل النشر

- [ ] إضافة Firebase Config الحقيقي
- [ ] إضافة OneSignal App ID
- [ ] اختبار جميع الشاشات
- [ ] اختبار الإشعارات
- [ ] إضافة أيقونة التطبيق
- [ ] تحديث اسم الحزمة
- [ ] اختبار على أجهزة مختلفة
- [ ] كتابة وصف للمتاجر
- [ ] التقاط Screenshots

## 🐛 Debug Commands

```bash
# مسح الكاش
flutter clean

# إعادة البناء
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# عرض الأجهزة المتاحة
flutter devices

# عرض logs
flutter logs

# تحليل الكود
flutter analyze
```

## 🎓 موارد مفيدة

- [Flutter Docs](https://docs.flutter.dev/)
- [Firebase Docs](https://firebase.google.com/docs)
- [OneSignal Docs](https://documentation.onesignal.com/)
- [Hive Docs](https://docs.hivedb.dev/)

## 💡 نصائح للأداء

1. استخدم `const` حيثما أمكن
2. استخدم `ListView.builder` للقوائم الطويلة
3. حافظ على Hive مُزامن مع Firestore
4. قلل من استدعاءات Firestore
5. استخدم Caching للصور

## 🔐 الأمان

- **لا تشارك** `google-services.json`
- **لا تشارك** OneSignal App ID في Git
- استخدم Firebase Security Rules
- تحقق من الأذونات على Android/iOS

---

**Happy Coding! 🚀**
