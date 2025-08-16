# تعليمات تشغيل تطبيق التذكيرات والملاحظات
# Setup Instructions for Reminders & Notes App

## المتطلبات الأساسية | Prerequisites

### 1. تثبيت Flutter SDK
```bash
# تحميل Flutter SDK من الموقع الرسمي
# Download Flutter SDK from official website
https://flutter.dev/docs/get-started/install

# إضافة Flutter إلى PATH
# Add Flutter to PATH
export PATH="$PATH:`pwd`/flutter/bin"

# التحقق من التثبيت
# Verify installation
flutter doctor
```

### 2. إعداد بيئة التطوير | Development Environment Setup
```bash
# تثبيت Android Studio
# Install Android Studio
# تحميل من: https://developer.android.com/studio

# تثبيت VS Code (اختياري)
# Install VS Code (optional)
# تحميل من: https://code.visualstudio.com/
```

## خطوات التشغيل | Running Steps

### 1. استنساخ المشروع | Clone Project
```bash
# نسخ مجلد المشروع إلى مكان مناسب
# Copy project folder to desired location
cp -r my_reminders_app /path/to/your/projects/
cd /path/to/your/projects/my_reminders_app
```

### 2. تثبيت التبعيات | Install Dependencies
```bash
# تثبيت packages المطلوبة
# Install required packages
flutter pub get

# توليد الملفات المطلوبة
# Generate required files
flutter packages pub run build_runner build
```

### 3. إعداد الجهاز | Device Setup

#### للأندرويد | For Android:
```bash
# تفعيل وضع المطور في الهاتف
# Enable developer mode on phone

# تفعيل USB Debugging
# Enable USB debugging

# التحقق من اتصال الجهاز
# Check device connection
flutter devices
```

#### للمحاكي | For Emulator:
```bash
# تشغيل محاكي Android
# Start Android emulator from Android Studio

# أو استخدام سطر الأوامر
# Or use command line
emulator -avd <emulator_name>
```

### 4. تشغيل التطبيق | Run Application
```bash
# تشغيل في وضع التطوير
# Run in development mode
flutter run

# تشغيل في وضع الإصدار
# Run in release mode
flutter run --release

# تشغيل مع Hot Reload
# Run with Hot Reload
flutter run --hot
```

## إعدادات إضافية | Additional Settings

### 1. تخصيص اسم التطبيق | Customize App Name
```yaml
# في pubspec.yaml
# In pubspec.yaml
name: my_reminders_app
description: تطبيق شامل لإدارة التذكيرات والملاحظات

# في AndroidManifest.xml
# In AndroidManifest.xml
android:label="تطبيقي للتذكيرات والملاحظات"
```

### 2. تخصيص أيقونة التطبيق | Customize App Icon
```bash
# إضافة أيقونة مخصصة
# Add custom icon
# ضع ملف الأيقونة في: android/app/src/main/res/mipmap-*/
# Place icon file in: android/app/src/main/res/mipmap-*/
```

### 3. إعداد الإشعارات | Notifications Setup
```bash
# الإشعارات تعمل تلقائياً على Android
# Notifications work automatically on Android

# للـ iOS قد تحتاج إعدادات إضافية
# For iOS additional setup may be required
```

## استكشاف الأخطاء | Troubleshooting

### مشاكل شائعة | Common Issues

#### 1. خطأ في pub get
```bash
# حذف pubspec.lock وإعادة التثبيت
# Delete pubspec.lock and reinstall
rm pubspec.lock
flutter clean
flutter pub get
```

#### 2. مشاكل في build_runner
```bash
# إعادة توليد الملفات
# Regenerate files
flutter packages pub run build_runner clean
flutter packages pub run build_runner build --delete-conflicting-outputs
```

#### 3. مشاكل في Gradle
```bash
# تنظيف مجلد build
# Clean build folder
flutter clean
cd android
./gradlew clean
cd ..
flutter pub get
```

#### 4. مشاكل في الإشعارات
```bash
# التأكد من الصلاحيات في AndroidManifest.xml
# Check permissions in AndroidManifest.xml

# إعادة تثبيت التطبيق
# Reinstall the app
flutter clean
flutter run
```

## اختبار التطبيق | Testing the App

### 1. اختبار الوظائف الأساسية | Basic Functionality Testing
- [ ] إنشاء تذكير جديد
- [ ] تحرير التذكير
- [ ] حذف التذكير
- [ ] إنشاء ملاحظة جديدة
- [ ] تحرير الملاحظة
- [ ] إنشاء قسم جديد
- [ ] البحث في التذكيرات والملاحظات
- [ ] تغيير اللغة
- [ ] تغيير الثيم

### 2. اختبار الإشعارات | Notifications Testing
- [ ] إنشاء تذكير مع إشعار
- [ ] التحقق من وصول الإشعار في الوقت المحدد
- [ ] اختبار الإشعارات عند إعادة تشغيل الجهاز

### 3. اختبار الأداء | Performance Testing
- [ ] سرعة فتح التطبيق
- [ ] سلاسة التنقل بين الشاشات
- [ ] استجابة البحث
- [ ] حفظ البيانات

## بناء APK للنشر | Building APK for Release

```bash
# بناء APK للإصدار
# Build release APK
flutter build apk --release

# بناء Bundle للـ Play Store
# Build bundle for Play Store
flutter build appbundle --release

# الملفات ستكون في:
# Files will be in:
# build/app/outputs/flutter-apk/app-release.apk
# build/app/outputs/bundle/release/app-release.aab
```

## الدعم والمساعدة | Support & Help

### موارد مفيدة | Useful Resources
- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Guide](https://dart.dev/guides)
- [Material Design Guidelines](https://material.io/design)

### في حالة المشاكل | In Case of Issues
1. تحقق من `flutter doctor` للتأكد من سلامة البيئة
2. راجع ملفات log للأخطاء التفصيلية
3. تأكد من تحديث Flutter SDK إلى آخر إصدار
4. راجع GitHub Issues للمشاكل الشائعة

---

**ملاحظة**: هذا التطبيق تم تطويره باستخدام Flutter 3.0+ ويتطلب Android API 21+ للعمل بشكل صحيح.

**Note**: This app was developed using Flutter 3.0+ and requires Android API 21+ to work properly.

