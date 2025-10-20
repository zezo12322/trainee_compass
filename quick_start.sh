#!/bin/bash
# 🚀 سكريبت البدء السريع لمشروع بوصلة المتدرب

echo "🧭 بوصلة المتدرب - سكريبت الإعداد السريع"
echo "============================================"
echo ""

# التحقق من Flutter
echo "📱 التحقق من Flutter..."
if ! command -v flutter &> /dev/null; then
    echo "❌ خطأ: Flutter غير مثبت!"
    echo "الرجاء تثبيت Flutter من: https://flutter.dev/docs/get-started/install"
    exit 1
fi

echo "✅ Flutter مثبت"
flutter --version
echo ""

# تثبيت المكتبات
echo "📦 تثبيت المكتبات..."
flutter pub get

if [ $? -eq 0 ]; then
    echo "✅ تم تثبيت المكتبات بنجاح"
else
    echo "❌ فشل تثبيت المكتبات"
    exit 1
fi
echo ""

# تشغيل build_runner
echo "🔨 إنشاء الملفات المولدة (Hive)..."
flutter pub run build_runner build --delete-conflicting-outputs

if [ $? -eq 0 ]; then
    echo "✅ تم إنشاء الملفات المولدة"
else
    echo "⚠️ تحذير: فشل build_runner (يمكن المتابعة)"
fi
echo ""

# التحقق من Firebase
echo "🔥 التحقق من إعداد Firebase..."
if [ -f "android/app/google-services.json" ]; then
    echo "✅ ملف google-services.json موجود"
else
    echo "⚠️ تحذير: ملف google-services.json غير موجود"
    echo "   يجب إضافته قبل التشغيل"
    echo "   راجع: SETUP_GUIDE.md"
fi
echo ""

# التحقق من الخطوط
echo "📝 التحقق من الخطوط..."
if [ -d "assets/fonts" ] && [ "$(ls -A assets/fonts/*.ttf 2>/dev/null)" ]; then
    echo "✅ خطوط Cairo موجودة"
else
    echo "⚠️ تحذير: خطوط Cairo غير موجودة"
    echo "   حملها من: https://fonts.google.com/specimen/Cairo"
    echo "   ضعها في: assets/fonts/"
fi
echo ""

# عرض الأجهزة المتاحة
echo "📱 الأجهزة المتاحة:"
flutter devices
echo ""

# السؤال عن التشغيل
echo "هل تريد تشغيل التطبيق الآن؟ (y/n)"
read -r answer

if [ "$answer" = "y" ] || [ "$answer" = "Y" ]; then
    echo ""
    echo "🚀 تشغيل التطبيق..."
    flutter run
else
    echo ""
    echo "✅ الإعداد مكتمل!"
    echo ""
    echo "للتشغيل لاحقاً، استخدم:"
    echo "  flutter run"
    echo ""
    echo "📖 اقرأ NEXT_STEPS.md لمعرفة الخطوات التالية"
fi
