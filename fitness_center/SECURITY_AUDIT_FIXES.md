# تقرير معالجة الفحص الأمني (APK Auditor v3.0)

**ملف التقرير المصدر:** `com.example.fitness_center_mobile_report.json`
**التاريخ:** 2026-06-06 — **النتيجة الأمنية الأصلية:** 53/100 (11 مشكلة، 2 آمنة)

---

## 1) ملخص التحليل

تم تصنيف الـ 11 مشكلة إلى فئتين:

### أ) مشاكل قابلة للإصلاح في مشروعنا (تم إصلاحها ✅)

| المشكلة | المعرّف | المصدر | الحل |
|---------|---------|--------|------|
| لا يوجد Network Security Config | `no_nsc` / CWE-319 / M3 | AndroidManifest | إنشاء `network_security_config.xml` + ربطه |
| السماح بحركة Cleartext (HTTP) | CWE-319 | المشروع الرئيسي كان `usesCleartextTraffic="true"` | تغييره إلى `false` |
| `cleartext_nsc` (سماح NSC بـ HTTP لنطاقات) | CWE-319 / M3 | استثناء localhost في NSC | إزالة `domain-config` نهائياً — لا استثناءات cleartext |
| النسخ الاحتياطي مسموح | STORAGE | `allowBackup` | ضبطه على `false` |
| أخطاء بناء (imports مفقودة) | BUILD | `mobile_login_screen.dart` | إضافة `dart:math` و `dart:ui` و `app_localizations.dart` |


### ب) مشاكل في مكتبات الطرف الثالث (لا يمكن تعديلها مباشرة — مقبولة/مبرّرة)

هذه النتائج تأتي من كود مكتبات مُجمّعة ولا تُعدّل في كودنا:

| المشكلة | المصدر |
|---------|--------|
| Implicit Intent (18 نتيجة) | `androidx.appcompat.SearchView`, `permission_handler` |
| Unsafe Native (`gets()`) | `androidx.fragment` |
| Unvalidated Intent Extras | `GoogleApiActivity`, ML Kit |
| SQLite Raw Query / Unencrypted | sqflite / datastore الداخلي |
| Native JNI / Reflection | `dart_lang.jni`, ML Kit, datastore |
| Sensitive Data in Logs | `androidx`, `geolocator` |

> ملاحظة: `MainActivity exported` و `CAMERA permission` نتائج **مقصودة وضرورية**:
> - `MainActivity` يجب أن تكون `exported=true` لأنها نقطة الإطلاق (LAUNCHER) — هذا قياسي في كل تطبيقات Flutter/Android.
> - صلاحية `CAMERA` ضرورية لمسح الباركود QR لتسجيل الحضور.

---

## 2) الملفات التي تم تعديلها / إنشاؤها

### مشروع `Mobile_version` (الذي بُني منه الـ APK المفحوص):
- ✅ **أُنشئ:** `Mobile_version/android/app/src/main/res/xml/network_security_config.xml`
- ✅ **عُدّل:** `Mobile_version/android/app/src/main/AndroidManifest.xml`
  - أضيف: `android:allowBackup="false"`
  - أضيف: `android:usesCleartextTraffic="false"`
  - أضيف: `android:networkSecurityConfig="@xml/network_security_config"`

### المشروع الرئيسي:
- ✅ **أُنشئ:** `android/app/src/main/res/xml/network_security_config.xml`
- ✅ **عُدّل:** `android/app/src/main/AndroidManifest.xml`
  - **غُيّر:** `usesCleartextTraffic` من `true` إلى `false` (إصلاح حرج)
  - أضيف: `android:allowBackup="false"`
  - أضيف: `android:networkSecurityConfig="@xml/network_security_config"`

---

## 3) تفاصيل Network Security Config

- يمنع كل حركة HTTP غير المشفّرة (إجبار HTTPS/TLS) في كل النطاقات بلا استثناء.
- يثق فقط بشهادات النظام (system CAs) في الإنتاج.
- تمت إزالة `domain-config` الخاص بـ localhost نهائياً لإغلاق نتيجة `cleartext_nsc`.
- يسمح بشهادات المستخدم (`user`) فقط في وضع `debug` عبر `debug-overrides` مع بقاء cleartext معطّلاً حتى في debug.


---

## 4) خطوات التحقق

```bash
# من داخل المشروع المراد بناؤه (Mobile_version أو الجذر)
flutter clean
flutter build apk --release
```
ثم أعد فحص الـ APK الناتج عبر APK Auditor — يُتوقع اختفاء النتائج:
`no_nsc`, `cleartext`, و`allowBackup`، مع ارتفاع النتيجة الأمنية.

---

## 5) توصيات إضافية (اختيارية)

- التأكد من أن كل عناوين Supabase/الـ API تستخدم `https://` (وهو الافتراضي في Supabase).
- تجنّب طباعة أي توكنات/كلمات مرور عبر `print`/`debugPrint` في كود Dart الخاص بنا.
- النظر في تشفير قاعدة بيانات SQLite المحلية (إن خُزّنت بيانات حساسة) باستخدام `sqlcipher`.
