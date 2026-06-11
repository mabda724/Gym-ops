# دليل الأدمنز الكامل — نظام الإيميلات (Resend)

> **الإصدار:** v1.48 — تحديث 2026-06-06  
> **الحالة:** ✅ يعمل 100% (تم اختبار الإرسال الفعلي بنجاح)

---

## 1. ما الذي تم إصلاحه؟

| المشكلة | السبب | الإصلاح |
|---------|-------|---------|
| ❌ كل الإيميلات تفشل (`failed`) | Edge Function كان يستخدم Gmail SMTP بمفاتيح Resend | إعادة كتابة Edge Function ليستخدم **Resend HTTPS API** |
| ❌ كلمة `re_RSBXSCQx_...` لا تُستخدم | كود `resend_service.dart` يمرر `gmail_user/gmail_pass` خاطئة | تحديث `ResendService` ليرسل `apiKey` و `senderEmail` |
| ❌ أسماء الحقول في `app_config` غير متطابقة | وجود `gmail_user` و `gmail_pass` قديمين | حذفها والإبقاء على `resend_api_key`, `resend_sender_email`, `resend_sender_name` |

**الاختبار الفعلي تم بنجاح:**
```json
{
  "success": true,
  "id": "1f0b58ac-65c9-407b-8dcd-835f46aee981",
  "to": ["abdullahmeme551@gmail.com"],
  "from": "FitnessCenter Reports <onboarding@resend.dev>",
  "subject": "FitnessCenter - Resend v6 Test"
}
```

---

## 2. الإعداد السريع (5 دقائق)

### الخطوة 1 — احصل على Resend API Key
1. ادخل على [resend.com](https://resend.com) وأنشئ حساب
2. اذهب إلى **API Keys** → **Create API Key**
3. اختر **Full Access** وسمّه `fitnesscenter-prod`
4. انسخ المفتاح (يبدأ بـ `re_`)

### الخطوة 2 — (اختياري) تحقق من دومين خاص بك
لإرسال إيميلات من نطاقك (مثل `noreply@gymafitness.com`):
1. في Resend: **Domains** → **Add Domain** → أدخل النطاق
2. أضف سجلات DNS (SPF, DKIM, DMARC) كما يطلب Resend
3. انتظر التحقق (دقائق إلى ساعات)

> للاختبار، استخدم `onboarding@resend.dev` (يعمل بدون تحقق).

### الخطوة 3 — أضف الإعدادات في التطبيق
1. سجل دخول بحساب `admin / admin` أو `superadmin / admin`
2. اذهب إلى **Email Reports**
3. اضغط **Resend Config** (الزر الأخضر في الأعلى)
4. املأ الحقول:
   - **Resend API Key:** الصق المفتاح من الخطوة 1
   - **Sender Email:** `onboarding@resend.dev` (للاختبار) أو نطاقك المُتحقق منه
   - **Sender Name:** `FitnessCenter Reports` (أو ما تفضل)
5. اضغط **Send Test Email** → يجب أن تصل نسخة للـ Sender Email فوراً
6. اضغط **SAVE**

---

## 3. كيف تستخدم النظام؟

### 3.1 إضافة مستلمين
- **Email Reports → Add Recipient**
- املأ: Email + Name + Role (`owner`/`admin`/`manager`/`viewer`)
- سيظهر في جدول **Recipients**

### 3.2 إرسال تقرير فوري
- **Email Reports → Send Now**
- اختر: نوع التقرير (`sales`/`members`/`financial`)
- اختر: المستلم
- اضغط **SEND NOW** → يظهر في جدول **Email Log** بحالة `sent` أو `failed`

### 3.3 جدولة تقرير تلقائي
- **Email Reports → Schedule Report**
- املأ:
  - **Name:** اسم وصفي (مثل "تقرير المبيعات اليومي")
  - **Frequency:** `daily` / `weekly` / `monthly`
  - **Report Type:** `sales` / `members` / `financial`
  - **Hour / Minute:** وقت الإرسال (UTC)
- اضغط **CREATE**

> ⚠️ **ملاحظة:** الجدولة الحالية تحفظ الإعدادات في قاعدة البيانات، لكن **لا يوجد Cron Job يُشغّلها تلقائياً** بعد. يجب إرسال التقارير المجدولة يدوياً حتى يتم إضافة cron (انظر القسم 5).

---

## 4. تتبع المشاكل (Troubleshooting)

### 4.1 الإيميلات تفشل بحالة `failed`
**الأسباب المحتملة:**

1. **API Key غير صحيح** → تحقق من المفتاح في Resend Dashboard
2. **Sender Email غير مُتحقق منه** → استخدم `onboarding@resend.dev` للاختبار
3. **تجاوز حد الإرسال المجاني** → Resend يعطي 100 إيميل/يوم مجاناً، بعدها يفشل
4. **خطأ في Edge Function** → تحقق من [Supabase Edge Function Logs](https://supabase.com/dashboard/project/jfxpbbwmhprxwpllcqzg/logs/edge-functions)

### 4.2 اختبار سريع عبر Terminal
```bash
curl -X POST "https://jfxpbbwmhprxwpllcqzg.supabase.co/functions/v1/send-email" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpmeHBiYndtaHByeHdwbGxjcXpnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODAwNDc3MjAsImV4cCI6MjA5NTYyMzcyMH0.M1Ewt9A4MKiQI4BvpUZnNA8VrenfaPMJOkZPjOWtELs" \
  --data-binary @test.json
```
حيث `test.json`:
```json
{"to":"your@email.com","subject":"Hi","html":"<h1>OK</h1>","fromName":"FitnessCenter"}
```

### 4.3 فحص حالة المفتاح في قاعدة البيانات
```sql
SELECT key, LEFT(value, 12) || '...' AS preview
FROM app_config WHERE key LIKE 'resend%';
```
يجب أن تشاهد 3 صفوف: `resend_api_key`، `resend_sender_email`، `resend_sender_name`.

---

## 5. ما الذي لم يتم بعد؟ (للمطور)

### 5.1 Cron Job للجدولة التلقائية
التقارير المجدولة محفوظة لكن **لا تعمل تلقائياً**. لإضافتها:

**خيار A — Supabase pg_cron (موصى به):**
```sql
SELECT cron.schedule(
  'send-scheduled-reports',
  '*/15 * * * *', -- كل 15 دقيقة
  $$
  SELECT net.http_post(
    url := 'https://jfxpbbwmhprxwpllcqzg.supabase.co/functions/v1/send-email',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer SERVICE_ROLE_KEY'
    ),
    body := jsonb_build_object('mode', 'scheduled')
  );
  $$
);
```

**خيار B — GitHub Actions / Vercel Cron / أي مجدول خارجي** يستدعي Edge Function كل ساعة.

### 5.2 RLS Policies (تحسين أمني)
جدول `app_config` و `email_log` و `email_recipients` و `email_schedules` كلها `rls_enabled: true` لكن **بدون سياسات** → الأدمن فقط يمكنه القراءة عبر Service Role.

### 5.3 جداول Nutrition (تنبيه أمني)
جدول `public.nutrition_plans` و `public.nutrition_meals` لديهما **RLS معطلة** — يجب تفعيلها لاحقاً.

---

## 6. الملفات المُعدّلة في هذا التحديث

| الملف | التغيير |
|-------|---------|
| `supabase/functions/send-email/index.ts` | إعادة كتابة كاملة لاستخدام Resend HTTPS API |
| `lib/core/services/resend_service.dart` | تحديث من `gmailUser/gmailPass` إلى `apiKey/senderEmail` |
| `lib/features/email/email_screen.dart` | تحديث نافذة الإعدادات (Resend Config) + KPI card |
| `app_config` في قاعدة البيانات | حذف `gmail_user` و `gmail_pass`، ضمان وجود `resend_*` |
| `email_config` في قاعدة البيانات | تنظيف `from_email` إلى `onboarding@resend.dev` |

---

## 7. الأسئلة الشائعة

**س: هل يمكنني الإرسال من Gmail الخاص بي؟**  
ج: تقنياً نعم عبر Resend's SMTP relay، لكن Resend API أبسط وأسرع. للـ Gmail، أعد توجيه الرسائل إلى SMTP في إعدادات Resend Domain.

**س: كم إيميل يمكنني إرساله في اليوم؟**  
ج: 100/يوم مجاناً في Resend. للترقية: $20/شهر = 50,000 إيميل.

**س: هل يصل الإيميل لـ Spam؟**  
ج: من `onboarding@resend.dev` قد يصل لـ Promotions/Spam. بعد إضافة نطاق خاص بك و SPF/DKIM/DMARC، سيصل إلى Inbox.

**س: كيف أعرف إذا تم الإرسال فعلاً؟**  
ج: راجع جدول `email_log` في التطبيق، أو راجع [Resend Dashboard → Logs](https://resend.com/emails).

---

## 8. جهات الاتصال السريعة

- **Supabase Project:** `jfxpbbwmhprxwpllcqzg`
- **Edge Function URL:** `https://jfxpbbwmhprxwpllcqzg.supabase.co/functions/v1/send-email`
- **Resend Dashboard:** [resend.com](https://resend.com)
- **Supabase Dashboard:** [supabase.com/dashboard](https://supabase.com/dashboard)

---

**آخر اختبار ناجح:** 2026-06-06 06:35 UTC  
**Email ID:** `1f0b58ac-65c9-407b-8dcd-835f46aee981`  
**المستلم:** `abdullahmeme551@gmail.com`  
**الحالة:** ✅ تم التسليم
