# 💡 نصائح وحيل - بوصلة المتدرب

<div dir="rtl">

## 🎯 نصائح عامة للتطوير

### 1. استخدم Hot Reload بذكاء
```
r - Hot Reload (سريع)
R - Hot Restart (يعيد تشغيل التطبيق)
```
- استخدم `r` للتغييرات البسيطة في UI
- استخدم `R` عند تغيير Models أو Services

### 2. تنظيم الـ Imports
```dart
// ترتيب صحيح:
// 1. Flutter imports
import 'package:flutter/material.dart';

// 2. Package imports
import 'package:firebase_auth/firebase_auth.dart';

// 3. Local imports
import '../models/habit_model.dart';
```

### 3. استخدم const حيثما أمكن
```dart
// ❌ سيء
Text('مرحباً')

// ✅ جيد
const Text('مرحباً')
```
هذا يحسن الأداء بشكل كبير!

---

## 🔥 Firebase Tips

### 1. قواعد الأمان (Security Rules)
```javascript
// في Firestore Rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      // السماح بالقراءة/الكتابة فقط للمستخدم نفسه
      allow read, write: if request.auth != null 
                         && request.auth.uid == userId;
    }
  }
}
```

### 2. Offline Persistence
Firestore يدعم Offline بشكل تلقائي، لكن يمكن تفعيله يدوياً:
```dart
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

### 3. Batch Operations
لتحسين الأداء:
```dart
final batch = FirebaseFirestore.instance.batch();

batch.set(docRef1, data1);
batch.update(docRef2, data2);
batch.delete(docRef3);

await batch.commit(); // عملية واحدة فقط!
```

---

## 📱 UI/UX Tips

### 1. Responsive Design
```dart
// استخدم MediaQuery
final width = MediaQuery.of(context).size.width;
final height = MediaQuery.of(context).size.height;

// أو استخدم LayoutBuilder
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 600) {
      return TabletLayout();
    }
    return MobileLayout();
  },
);
```

### 2. Safe Area
دائماً استخدم SafeArea للتطبيقات:
```dart
Scaffold(
  body: SafeArea(
    child: YourContent(),
  ),
);
```

### 3. Custom Fonts بشكل صحيح
```dart
Text(
  'نص عربي',
  style: TextStyle(
    fontFamily: 'Cairo',
    fontSize: 16,
    fontWeight: FontWeight.w600,
  ),
);
```

---

## 🎨 Animation Tips

### 1. استخدام flutter_animate
```dart
// بسيط وقوي!
child.animate()
  .fadeIn(duration: 300.ms)
  .scale(delay: 100.ms)
  .shimmer(delay: 200.ms, duration: 1000.ms);
```

### 2. Hero Animations
```dart
// في الشاشة الأولى
Hero(
  tag: 'habitIcon',
  child: Icon(Icons.book),
);

// في الشاشة الثانية (نفس الـ tag)
Hero(
  tag: 'habitIcon',
  child: Icon(Icons.book),
);
```

### 3. Implicit Animations
```dart
AnimatedContainer(
  duration: Duration(milliseconds: 300),
  curve: Curves.easeInOut,
  width: isExpanded ? 200 : 100,
  height: isExpanded ? 200 : 100,
  color: isExpanded ? Colors.blue : Colors.red,
);
```

---

## 🔔 OneSignal Tips

### 1. Test Notifications
في OneSignal Dashboard:
- اذهب لـ "New Push"
- اختر "Send to Test Device"
- استخدم Player ID للاختبار

### 2. Segmentation
```dart
// إرسال لمستخدمين محددين
OneSignal.User.addTag("habit_type", "reading");
OneSignal.User.addTag("streak", "30+");
```

### 3. Rich Notifications
```dart
// صورة في الإشعار
{
  "headings": {"en": "Great Job!"},
  "contents": {"en": "30 days streak! 🔥"},
  "big_picture": "https://yourapp.com/images/congrats.jpg"
}
```

---

## 🗄️ Hive Tips

### 1. تحديث Models
بعد تعديل Model، **لا تنسَ**:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 2. Lazy Box للأداء
```dart
// للبيانات الكبيرة
final box = await Hive.openLazyBox('big_data');

// القراءة Lazy
final data = await box.get('key');
```

### 3. Compaction
```dart
// تنظيف الـ Box
await box.compact();

// أو تلقائياً
Hive.box('habits').compact();
```

---

## 🐛 Debugging Tips

### 1. Print Debugging
```dart
// بدلاً من print
import 'package:flutter/foundation.dart';

debugPrint('Debug message'); // يظهر فقط في Debug mode

if (kDebugMode) {
  print('This is debug only');
}
```

### 2. Flutter DevTools
```bash
# افتح DevTools
flutter pub global activate devtools
flutter pub global run devtools
```
ثم اذهب لـ: http://127.0.0.1:9100

### 3. Assert للتحقق
```dart
assert(habit.name.isNotEmpty, 'Habit name cannot be empty');
```

---

## ⚡ Performance Tips

### 1. ListView.builder دائماً
```dart
// ❌ سيء (لقوائم كبيرة)
ListView(
  children: items.map((item) => ItemWidget(item)).toList(),
);

// ✅ جيد
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemWidget(items[index]),
);
```

### 2. Keys للـ Widgets
```dart
ListView.builder(
  itemBuilder: (context, index) {
    return HabitCard(
      key: ValueKey(habits[index].id), // مهم!
      habit: habits[index],
    );
  },
);
```

### 3. Avoid setState في Loops
```dart
// ❌ سيء
for (var item in items) {
  setState(() {
    // تحديث
  });
}

// ✅ جيد
for (var item in items) {
  // تحضير البيانات
}
setState(() {
  // تحديث واحد فقط
});
```

---

## 📦 Build & Deploy Tips

### 1. تصغير الحجم
```yaml
# في android/app/build.gradle
android {
  buildTypes {
    release {
      minifyEnabled true
      shrinkResources true
    }
  }
}
```

### 2. Version Management
```yaml
# في pubspec.yaml
version: 1.0.0+1
# 1.0.0 = version name (للمستخدمين)
# +1 = version code (للمتاجر)
```

عند التحديث:
```yaml
version: 1.0.1+2  # نسخة جديدة
```

### 3. Build Commands
```bash
# Android APK
flutter build apk --release --split-per-abi

# Android Bundle (للـ Play Store)
flutter build appbundle --release

# iOS
flutter build ios --release

# معلومات الحجم
flutter build apk --analyze-size
```

---

## 🧪 Testing Tips

### 1. Widget Tests
```dart
testWidgets('Complete button test', (tester) async {
  await tester.pumpWidget(MyApp());
  
  // ابحث عن الزر
  final button = find.text('أنجزت اليوم');
  expect(button, findsOneWidget);
  
  // اضغط عليه
  await tester.tap(button);
  await tester.pump();
  
  // تحقق من النتيجة
  expect(find.text('رائع!'), findsOneWidget);
});
```

### 2. Mock Firebase
```dart
// استخدم firebase_auth_mocks
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

final auth = MockFirebaseAuth();
final user = MockUser(uid: '123', email: 'test@test.com');
```

---

## 🎓 Best Practices

### 1. Error Handling
```dart
// دائماً استخدم try-catch
try {
  await someAsyncOperation();
} on FirebaseException catch (e) {
  // معالجة خاصة لـ Firebase
  print('Firebase Error: ${e.code}');
} catch (e) {
  // معالجة عامة
  print('Error: $e');
} finally {
  // تنظيف (مثل إخفاء Loading)
  setState(() => isLoading = false);
}
```

### 2. Null Safety
```dart
// استخدم ??
final name = user.displayName ?? 'مستخدم جديد';

// استخدم ?.
final email = user?.email;

// استخدم !? بحذر فقط عند التأكد
final id = user!.uid; // احذر من null!
```

### 3. Async/Await
```dart
// ❌ سيء
void loadData() {
  fetchData().then((data) {
    setState(() {
      this.data = data;
    });
  });
}

// ✅ جيد
Future<void> loadData() async {
  final data = await fetchData();
  setState(() {
    this.data = data;
  });
}
```

---

## 🔐 Security Tips

### 1. لا تشارك API Keys
```dart
// ❌ سيء
const apiKey = 'sk_live_123456789';

// ✅ جيد - استخدم .env
import 'package:flutter_dotenv/flutter_dotenv.dart';

final apiKey = dotenv.env['API_KEY']!;
```

### 2. Validate Input
```dart
final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

if (!emailRegex.hasMatch(email)) {
  return 'البريد الإلكتروني غير صالح';
}
```

---

## 📖 موارد إضافية

### Documentation
- [Flutter Docs](https://docs.flutter.dev/)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Firebase Flutter](https://firebase.flutter.dev/)

### Packages مفيدة
- `flutter_animate` - رسوم متحركة سهلة
- `dio` - HTTP client أفضل
- `freezed` - Data classes
- `riverpod` - State management متقدم
- `go_router` - Navigation محسن

### Learning Resources
- [Flutter Codelabs](https://docs.flutter.dev/codelabs)
- [Fireship.io](https://fireship.io/) - فيديوهات قصيرة
- [Reso Coder](https://resocoder.com/) - دروس متقدمة

---

## 🎯 خلاصة النصائح الذهبية

1. ✅ استخدم `const` حيثما أمكن
2. ✅ استخدم `ListView.builder` للقوائم
3. ✅ معالجة الأخطاء دائماً
4. ✅ null safety مهم جداً
5. ✅ اختبر على أجهزة حقيقية
6. ✅ تابع الـ logs
7. ✅ commit بانتظام
8. ✅ اقرأ error messages بعناية
9. ✅ استخدم DevTools
10. ✅ لا تتعجل - البساطة أولاً

---

**تذكر: الكود الجيد هو الكود الذي يعمل، وليس الكود المعقد!** 🚀

</div>
