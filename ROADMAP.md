# 🗺️ خارطة طريق المشروع - بوصلة المتدرب

<div dir="rtl">

## 📊 الحالة الحالية

### ✅ تم الإنجاز (Phase 1 - Foundation)
- [x] إنشاء هيكل المشروع الكامل
- [x] إضافة جميع المكتبات المطلوبة
- [x] بناء Models (Habit, User)
- [x] بناء Services (Auth, Database, Notification)
- [x] بناء Widgets مخصصة (Button, TextField)
- [x] إنشاء نظام Theme كامل
- [x] بناء شاشة Splash (كاملة)
- [x] بناء شاشة Login (كاملة)
- [x] توثيق شامل (4 ملفات دليل)

**التقدم: 60% من البنية الأساسية ✅**

---

## 🎯 Phase 2 - Core Screens (الأولوية العليا)

### 2.1 شاشة التسجيل (SignUpScreen)
**الوقت المتوقع: 2-3 ساعات**

- [ ] Form validation كامل
- [ ] التكامل مع AuthService
- [ ] معالجة الأخطاء
- [ ] UI/UX مطابق لـ LoginScreen
- [ ] Animation انتقالية

**الملفات:**
- `lib/screens/auth/signup_screen.dart`

---

### 2.2 شاشة Onboarding (أهم شاشة! ⭐)
**الوقت المتوقع: 4-6 ساعات**

#### المرحلة 1: الأسئلة
- [ ] شاشة ترحيب جذابة
- [ ] سؤال: "ما هي العادة؟"
  - [ ] أمثلة مقترحة (القراءة، الرياضة، الخ)
  - [ ] حقل إدخال مخصص
- [ ] سؤال: "لماذا تريد بناء هذه العادة؟" (الأهم!)
  - [ ] نص تحفيزي للشرح
  - [ ] حقل نصي كبير
  - [ ] أمثلة ملهمة

#### المرحلة 2: التخصيص
- [ ] اختيار أيقونة للعادة
- [ ] اختيار لون للعادة
- [ ] تحديد وقت التذكير

#### المرحلة 3: الحفظ
- [ ] حفظ في Hive
- [ ] حفظ في Firestore
- [ ] Animation احتفالية
- [ ] الانتقال للـ Dashboard

**الملفات:**
- `lib/screens/onboarding/onboarding_screen.dart`
- `lib/screens/onboarding/widgets/` (widgets فرعية)

**الإلهام:**
- Fabulous Onboarding
- أسئلة عميقة وإيجابية
- رسومات جميلة (استخدم Lottie)

---

### 2.3 الشاشة الرئيسية (DashboardScreen) ⭐
**الوقت المتوقع: 5-7 ساعات**

#### القسم العلوي
- [ ] عرض اسم المستخدم وتحية
- [ ] تاريخ اليوم بالعربية

#### البطاقة الرئيسية (Main Card)
- [ ] عرض اسم العادة مع الأيقونة
- [ ] عرض **جملة "لماذا"** بخط واضح وكبير
- [ ] لون خلفية مُخصص حسب العادة

#### عرض الـ Streak
- [ ] أيقونة 🔥
- [ ] "X أيام متتالية"
- [ ] ألوان تتغير حسب الرقم:
  - 0-6 أيام: رمادي
  - 7-29 أيام: برتقالي
  - 30+ أيام: ذهبي

#### الزر الرئيسي
- [ ] زر "أنجزت اليوم" (ضخم وواضح)
- [ ] حالتان:
  - لم يُنجز: لون أساسي
  - تم الإنجاز: أخضر مع ✅
- [ ] عند الضغط:
  - [ ] Haptic Feedback
  - [ ] Animation (scale + fade)
  - [ ] Confetti (إذا Streak > 7)
  - [ ] Toast تهنئة
  - [ ] تحديث UI

#### القسم السفلي
- [ ] إحصائيات سريعة:
  - إنجازات هذا الأسبوع
  - إنجازات هذا الشهر
  - أطول Streak
- [ ] زر للذهاب للإحصائيات التفصيلية

#### Bottom Navigation
- [ ] Dashboard (نشط)
- [ ] Stats
- [ ] Profile

**الملفات:**
- `lib/screens/dashboard/dashboard_screen.dart`
- `lib/screens/dashboard/widgets/habit_card.dart`
- `lib/screens/dashboard/widgets/streak_display.dart`
- `lib/screens/dashboard/widgets/complete_button.dart`

**الإلهام:**
- Streaks - البساطة
- زر كبير واحد = رضا فوري

---

### 2.4 شاشة الإحصائيات (StatsScreen)
**الوقت المتوقع: 4-5 ساعات**

#### التقويم
- [ ] استخدام table_calendar
- [ ] تلوين الأيام المُنجزة (أخضر)
- [ ] الأيام الفائتة (رمادي)
- [ ] اليوم الحالي (تظليل)

#### بطاقات الإحصائيات
- [ ] أطول Streak (مع أيقونة 🏆)
- [ ] إجمالي الإنجازات
- [ ] نسبة النجاح (%)
- [ ] أيام نشطة متتالية حالياً

#### رسم بياني (اختياري)
- [ ] رسم بياني أسبوعي
- [ ] رسم بياني شهري

#### المعالم (Milestones)
- [ ] شارات للإنجازات:
  - 🥉 7 أيام
  - 🥈 30 يوماً
  - 🥇 100 يوم

**الملفات:**
- `lib/screens/stats/stats_screen.dart`
- `lib/screens/stats/widgets/calendar_widget.dart`
- `lib/screens/stats/widgets/stat_card.dart`

**الإلهام:**
- TickTick Stats
- واضح ومرئي

---

## 🚀 Phase 3 - Enhanced Features (الميزات المتقدمة)

### 3.1 Animations & Feedback
**الوقت المتوقع: 2-3 ساعات**

- [ ] Haptic Feedback عند:
  - تسجيل الإنجاز
  - الوصول لـ Milestone
- [ ] Confetti عند:
  - أول إنجاز
  - كل 7 أيام
  - كل 30 يوماً
- [ ] Animations باستخدام flutter_animate:
  - Page transitions
  - Button press
  - Card appearance

**الملفات:**
- `lib/utils/haptic_helper.dart`
- `lib/utils/animation_helper.dart`

---

### 3.2 نظام الإشعارات الكامل
**الوقت المتوقع: 3-4 ساعات**

#### إعداد OneSignal
- [ ] إضافة App ID
- [ ] إعداد Firebase Cloud Messaging
- [ ] اختبار الإشعارات

#### أنواع الإشعارات
- [ ] **Reminder** (التذكير):
  - وقت محدد من المستخدم
  - "حان وقت عادتك: [الاسم]"
  
- [ ] **Motivational** (التحفيزي):
  - قبل نهاية اليوم (9 مساءً)
  - يتضمن "جملة لماذا"
  - "لا تكسر السلسلة!"
  
- [ ] **Congratulatory** (التهنئة):
  - فوري بعد الإنجاز
  - يختلف حسب Streak
  
- [ ] **Milestone** (المعالم):
  - عند 7، 30، 100 يوم

#### لوحة التحكم
- [ ] إعدادات الإشعارات في Profile
- [ ] تفعيل/تعطيل كل نوع
- [ ] اختيار وقت التذكير

**الملفات:**
- `lib/screens/profile/notification_settings.dart`

---

### 3.3 شاشة الملف الشخصي (Profile)
**الوقت المتوقع: 2-3 ساعات**

- [ ] معلومات المستخدم
- [ ] تعديل الاسم/الصورة
- [ ] إعدادات الإشعارات
- [ ] تعديل العادة الحالية
- [ ] تسجيل الخروج
- [ ] حذف الحساب

**الملفات:**
- `lib/screens/profile/profile_screen.dart`

---

## 🎨 Phase 4 - Polish & Launch (التلميع والنشر)

### 4.1 UI/UX Improvements
**الوقت المتوقع: 2-3 ساعات**

- [ ] مراجعة جميع الشاشات
- [ ] توحيد الألوان
- [ ] تحسين الانتقالات
- [ ] إضافة Empty States
- [ ] إضافة Loading States
- [ ] تحسين معالجة الأخطاء

---

### 4.2 Testing (الاختبار)
**الوقت المتوقع: 3-4 ساعات**

- [ ] اختبار على Android
- [ ] اختبار على iOS
- [ ] اختبار الإنترنت البطيء
- [ ] اختبار Offline Mode
- [ ] اختبار الإشعارات
- [ ] اختبار على أحجام شاشات مختلفة

---

### 4.3 App Icon & Branding
**الوقت المتوقع: 1-2 ساعات**

- [ ] تصميم أيقونة التطبيق
- [ ] إضافة باستخدام flutter_launcher_icons
- [ ] Splash Screen مخصص
- [ ] Screenshots للمتاجر

**الأدوات:**
```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1
```

---

### 4.4 Store Listing
**الوقت المتوقع: 2-3 ساعات**

#### Google Play
- [ ] وصف التطبيق (بالعربية والإنجليزية)
- [ ] Screenshots (6-8 صور)
- [ ] Feature Graphic
- [ ] Video (اختياري)
- [ ] Privacy Policy
- [ ] بناء AAB: `flutter build appbundle --release`

#### App Store
- [ ] نفس المحتوى
- [ ] بناء IPA: `flutter build ios --release`

---

## 📅 الجدول الزمني المقترح

### أسبوع 1: Core Screens
- يوم 1-2: SignUpScreen
- يوم 3-5: OnboardingScreen
- يوم 6-7: DashboardScreen (ابدأ)

### أسبوع 2: Dashboard & Stats
- يوم 1-3: DashboardScreen (أكمل)
- يوم 4-6: StatsScreen
- يوم 7: مراجعة وتحسينات

### أسبوع 3: Enhanced Features
- يوم 1-2: Animations & Haptic
- يوم 3-5: نظام الإشعارات
- يوم 6-7: ProfileScreen

### أسبوع 4: Testing & Launch
- يوم 1-2: UI/UX Polish
- يوم 3-4: Testing شامل
- يوم 5: App Icon & Branding
- يوم 6-7: Store Listing & النشر

**الإجمالي: حوالي شهر للنسخة الأولى** 🚀

---

## 🎯 المعالم الرئيسية (Milestones)

### Milestone 1: MVP (Minimum Viable Product)
- ✅ Auth
- ⏳ Onboarding
- ⏳ Dashboard (بسيط)
- ⏳ حفظ/استرجاع العادات

**Target: أسبوع 2**

### Milestone 2: Full Features
- ⏳ Stats Screen
- ⏳ Animations
- ⏳ Notifications

**Target: أسبوع 3**

### Milestone 3: Production Ready
- ⏳ Testing
- ⏳ Polish
- ⏳ Store Ready

**Target: أسبوع 4**

---

## 💡 نصائح للتطوير

### 1. ابدأ بالأهم
الأولوية: OnboardingScreen → DashboardScreen

### 2. اختبر باستمرار
بعد كل feature، اختبره على جهاز حقيقي

### 3. Commit بانتظام
```bash
git add .
git commit -m "feat: add onboarding screen"
git push
```

### 4. استخدم Hot Reload
Flutter's hot reload = سرعة في التطوير

### 5. لا تُعقد الأمور
ابدأ بسيط، ثم حسّن

---

## 📊 مؤشرات النجاح (KPIs)

عند الإطلاق، قس:
- [ ] معدل إكمال Onboarding (يجب > 70%)
- [ ] معدل الاستخدام اليومي
- [ ] متوسط Streak للمستخدمين
- [ ] معدل الاحتفاظ (Retention) بعد 7 أيام
- [ ] تقييمات المتاجر (هدف: 4.5+)

---

## 🎉 بعد الإطلاق

### Version 1.1 (Ideas)
- [ ] دعم عادات متعددة
- [ ] مشاركة الإنجازات
- [ ] Challenges مع الأصدقاء
- [ ] Dark Mode
- [ ] Widget للشاشة الرئيسية
- [ ] Apple Watch support
- [ ] Wear OS support

---

**هذه الخارطة دليلك للنجاح! ابدأ الآن! 🚀**

</div>
