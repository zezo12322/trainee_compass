@echo off
REM 🚀 سكريبت البدء السريع لمشروع بوصلة المتدرب - Windows

echo 🧭 بوصلة المتدرب - سكريبت الإعداد السريع
echo ============================================
echo.

REM التحقق من Flutter
echo 📱 التحقق من Flutter...
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ خطأ: Flutter غير مثبت!
    echo الرجاء تثبيت Flutter من: https://flutter.dev/docs/get-started/install
    pause
    exit /b 1
)

echo ✅ Flutter مثبت
flutter --version
echo.

REM تثبيت المكتبات
echo 📦 تثبيت المكتبات...
call flutter pub get

if %errorlevel% equ 0 (
    echo ✅ تم تثبيت المكتبات بنجاح
) else (
    echo ❌ فشل تثبيت المكتبات
    pause
    exit /b 1
)
echo.

REM تشغيل build_runner
echo 🔨 إنشاء الملفات المولدة (Hive)...
call flutter pub run build_runner build --delete-conflicting-outputs

if %errorlevel% equ 0 (
    echo ✅ تم إنشاء الملفات المولدة
) else (
    echo ⚠️ تحذير: فشل build_runner (يمكن المتابعة)
)
echo.

REM التحقق من Firebase
echo 🔥 التحقق من إعداد Firebase...
if exist "android\app\google-services.json" (
    echo ✅ ملف google-services.json موجود
) else (
    echo ⚠️ تحذير: ملف google-services.json غير موجود
    echo    يجب إضافته قبل التشغيل
    echo    راجع: SETUP_GUIDE.md
)
echo.

REM التحقق من الخطوط
echo 📝 التحقق من الخطوط...
if exist "assets\fonts\*.ttf" (
    echo ✅ خطوط Cairo موجودة
) else (
    echo ⚠️ تحذير: خطوط Cairo غير موجودة
    echo    حملها من: https://fonts.google.com/specimen/Cairo
    echo    ضعها في: assets\fonts\
)
echo.

REM عرض الأجهزة المتاحة
echo 📱 الأجهزة المتاحة:
call flutter devices
echo.

REM السؤال عن التشغيل
echo هل تريد تشغيل التطبيق الآن؟ (Y/N)
set /p answer=

if /i "%answer%"=="Y" (
    echo.
    echo 🚀 تشغيل التطبيق...
    call flutter run
) else (
    echo.
    echo ✅ الإعداد مكتمل!
    echo.
    echo للتشغيل لاحقاً، استخدم:
    echo   flutter run
    echo.
    echo 📖 اقرأ NEXT_STEPS.md لمعرفة الخطوات التالية
    pause
)
