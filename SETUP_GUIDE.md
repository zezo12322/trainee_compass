# دليل الإعداد والتشغيل - بوصلة المتدرب

<div dir="rtl">

## 📋 المحتويات
1. [المتطلبات الأساسية](#المتطلبات-الأساسية)
2. [إعداد Firebase](#إعداد-firebase)
3. [إعداد OneSignal](#إعداد-onesignal)
4. [تحميل الخطوط](#تحميل-الخطوط)
5. [تشغيل المشروع](#تشغيل-المشروع)
6. [حل المشاكل الشائعة](#حل-المشاكل-الشائعة)

---

## 🔧 المتطلبات الأساسية

قبل البدء، تأكد من تثبيت:

### 1. Flutter SDK
```bash
# تحقق من تثبيت Flutter
flutter --version

# يجب أن يكون الإصدار 3.9.0 أو أحدث
```

إذا لم يكن مثبتاً، حمله من: https://flutter.dev/docs/get-started/install

### 2. محرر الأكواد
- **VS Code** (مع إضافات Flutter & Dart)
- أو **Android Studio**

### 3. Android Studio / Xcode
- **Android Studio** لتطوير Android
- **Xcode** (Mac فقط) لتطوير iOS

---

## 🔥 إعداد Firebase

### الخطوة 1: إنشاء مشروع Firebase

1. اذهب إلى: https://console.firebase.google.com
2. اضغط "Add project" (إضافة مشروع)
3. اختر اسماً للمشروع: `trainee-compass`
4. فعّل Google Analytics (اختياري)
5. اضغط "Create project"

### الخطوة 2: إضافة تطبيق Android

1. في console.firebase.google.com، اضغط على أيقونة Android
2. أدخل اسم الحزمة:
   ```
   com.traineecompass.app
   ```
   (أو غيرها حسب تفضيلك)

3. حمّل ملف `google-services.json`
4. ضع الملف في:
   ```
   trainee_compass/android/app/google-services.json
   ```

5. أضف الأكواد التالية:

**في `android/build.gradle`:**
```gradle
buildscript {
    dependencies {
        // ... dependencies موجودة
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

**في `android/app/build.gradle`:**
```gradle
// في أسفل الملف
apply plugin: 'com.google.gms.google-services'
```

### الخطوة 3: إضافة تطبيق iOS (اختياري)

1. اضغط على أيقونة iOS
2. أدخل Bundle ID:
   ```
   com.traineecompass.app
   ```
3. حمّل `GoogleService-Info.plist`
4. افتح `ios/Runner.xcworkspace` في Xcode
5. اسحب الملف إلى مجلد `Runner` في Xcode

### الخطوة 4: تفعيل Authentication

1. في Firebase Console، اذهب لـ **Authentication**
2. اضغط "Get Started"
3. فعّل **Email/Password**:
   - اضغط على "Email/Password"
   - فعّل الخيار الأول (Email/Password)
   - احفظ

4. فعّل **Google Sign-In**:
   - اضغط على "Google"
   - فعّل الخيار
   - أدخل بريد الدعم الإلكتروني
   - احفظ

### الخطوة 5: تفعيل Cloud Firestore

1. اذهب لـ **Firestore Database**
2. اضغ "Create database"
3. اختر "Start in production mode"
4. اختر المنطقة الأقرب (مثل: `europe-west`)

5. أضف القواعد التالية:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // قواعد المستخدمين
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      // قواعد العادات
      match /habits/{habitId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

---

## 🔔 إعداد OneSignal

### الخطوة 1: إنشاء حساب

1. اذهب إلى: https://onesignal.com
2. سجل حساباً مجانياً
3. اضغط "New App/Website"
4. اختر اسماً: `Trainee Compass`

### الخطوة 2: إعداد Android

1. اختر منصة **Android**
2. سيطلب منك **Firebase Server Key**:
   - اذهب لـ Firebase Console
   - Project Settings → Cloud Messaging
   - انسخ **Server Key**
   - الصقه في OneSignal

3. أدخل اسم الحزمة: `com.traineecompass.app`

### الخطوة 3: إعداد iOS (اختياري)

1. اختر منصة **iOS**
2. حمّل ملف `.p12` certificate
3. أدخل password

### الخطوة 4: احصل على App ID

1. بعد الانتهاء، اذهب لـ **Settings → Keys & IDs**
2. انسخ **OneSignal App ID**
3. افتح ملف:
   ```
   lib/services/notification_service.dart
   ```
4. استبدل:
   ```dart
   static const String _oneSignalAppId = 'YOUR_ONESIGNAL_APP_ID';
   ```
   بـ:
   ```dart
   static const String _oneSignalAppId = 'your-actual-app-id-here';
   ```

---

## 📝 تحميل الخطوط

### الخطوة 1: تحميل خط Cairo

1. اذهب إلى: https://fonts.google.com/specimen/Cairo
2. اضغط "Download family"
3. فك ضغط الملف
4. انسخ الخطوط التالية:
   - `Cairo-Regular.ttf`
   - `Cairo-Medium.ttf`
   - `Cairo-SemiBold.ttf`
   - `Cairo-Bold.ttf`

### الخطوة 2: إضافة الخطوط للمشروع

1. الصق الملفات في:
   ```
   trainee_compass/assets/fonts/
   ```

2. الخطوط مُعرّفة مسبقاً في `pubspec.yaml` ✅

---

## ▶️ تشغيل المشروع

### 1. تثبيت المكتبات

```bash
cd trainee_compass
flutter pub get
```

### 2. تشغيل build_runner (لـ Hive)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

هذا الأمر سيُنشئ ملفات:
- `habit_model.g.dart`
- `user_model.g.dart`

### 3. تشغيل التطبيق

#### على Android:
```bash
flutter run
```

#### على iOS:
```bash
cd ios
pod install
cd ..
flutter run
```

#### على محاكي محدد:
```bash
# عرض الأجهزة المتاحة
flutter devices

# التشغيل على جهاز محدد
flutter run -d <device-id>
```

---

## 🐛 حل المشاكل الشائعة

### Problem 1: خطأ في Firebase
```
Error: google-services.json not found
```

**الحل:**
- تأكد من وجود الملف في: `android/app/google-services.json`
- تأكد من إضافة `apply plugin: 'com.google.gms.google-services'`

### Problem 2: خطأ في Hive
```
Error: No generated code for Habit
```

**الحل:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Problem 3: خطأ في الخطوط
```
Error: Font asset not found
```

**الحل:**
- تأكد من وجود ملفات الخطوط في `assets/fonts/`
- أو أزل تعريف الخطوط مؤقتاً من `pubspec.yaml`

### Problem 4: خطأ في OneSignal
```
OneSignal initialization failed
```

**الحل:**
- تأكد من إضافة App ID الصحيح
- تأكد من إعداد Firebase Cloud Messaging

### Problem 5: Gradle خطأ في
```
Could not resolve all files for configuration
```

**الحل:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

---

## 📱 اختبار التطبيق

### 1. اختبار التسجيل
- افتح التطبيق
- سجل حساباً جديداً
- تأكد من إنشاء المستخدم في Firebase Console

### 2. اختبار Onboarding
- أكمل أسئلة Onboarding
- تأكد من حفظ البيانات

### 3. اختبار العادة
- أضف عادة جديدة
- اضغط "أنجزت اليوم"
- تحقق من زيادة الـ Streak

### 4. اختبار الإشعارات
- في OneSignal Console
- اضغط "New Push"
- أرسل إشعار تجريبي
- تأكد من وصوله

---

## 🎨 تخصيص التطبيق

### تغيير الألوان

افتح `lib/theme/app_theme.dart`:

```dart
static const primaryColor = Color(0xFF6C63FF); // غير هذا
static const secondaryColor = Color(0xFF00D9A5); // وهذا
```

### تغيير اسم التطبيق

في `pubspec.yaml`:
```yaml
name: your_app_name
```

في `android/app/src/main/AndroidManifest.xml`:
```xml
<application android:label="اسم تطبيقك">
```

### تغيير الأيقونة

1. ضع أيقونة في `assets/icon.png`
2. استخدم حزمة `flutter_launcher_icons`

---

## 🚀 نشر التطبيق

### Android (Google Play)

```bash
flutter build apk --release
# أو
flutter build appbundle --release
```

الملف سيكون في:
```
build/app/outputs/bundle/release/app-release.aab
```

### iOS (App Store)

```bash
flutter build ios --release
```

ثم افتح Xcode للنشر.

---

## 📞 الدعم

إذا واجهت أي مشكلة:
1. تحقق من هذا الدليل أولاً
2. ابحث في [Flutter Issues](https://github.com/flutter/flutter/issues)
3. تواصل معنا: support@traineecompass.com

---

**بالتوفيق في بناء تطبيقك! 🎉**

</div>
