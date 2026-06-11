import 'package:flutter/material.dart';

class OnboardingStep {
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final GlobalKey? targetKey;
  final OnboardingPosition position;
  final IconData? icon;
  final bool isOptional;

  const OnboardingStep({
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    this.targetKey,
    this.position = OnboardingPosition.bottom,
    this.icon,
    this.isOptional = false,
  });
}

enum OnboardingPosition { top, bottom, left, right, center }

enum OnboardingTutorial {
  dashboard,
  members,
  subscriptions,
  coaches,
  schedule,
  pos,
  sessions,
  analytics,
  insights,
  users,
  permissions,
  branches,
  purchases,
  accessControl,
  security,
  email,
  licensing,
  mobileTrainee,
  mobileTrainer,
}

class OnboardingData {
  OnboardingData._();

  static Map<OnboardingTutorial, List<OnboardingStep>> get tutorials => {
        OnboardingTutorial.dashboard: _dashboardSteps,
        OnboardingTutorial.members: _membersSteps,
        OnboardingTutorial.subscriptions: _subscriptionsSteps,
        OnboardingTutorial.coaches: _coachesSteps,
        OnboardingTutorial.schedule: _scheduleSteps,
        OnboardingTutorial.pos: _posSteps,
        OnboardingTutorial.sessions: _sessionsSteps,
        OnboardingTutorial.analytics: _analyticsSteps,
        OnboardingTutorial.insights: _insightsSteps,
        OnboardingTutorial.users: _usersSteps,
        OnboardingTutorial.permissions: _permissionsSteps,
        OnboardingTutorial.branches: _branchesSteps,
        OnboardingTutorial.purchases: _purchasesSteps,
        OnboardingTutorial.accessControl: _accessControlSteps,
        OnboardingTutorial.security: _securitySteps,
        OnboardingTutorial.email: _emailSteps,
        OnboardingTutorial.licensing: _licensingSteps,
        OnboardingTutorial.mobileTrainee: _mobileTraineeSteps,
        OnboardingTutorial.mobileTrainer: _mobileTrainerSteps,
      };

  static String getTutorialName(OnboardingTutorial tutorial) {
    switch (tutorial) {
      case OnboardingTutorial.dashboard:
        return 'Dashboard';
      case OnboardingTutorial.members:
        return 'Members';
      case OnboardingTutorial.subscriptions:
        return 'Subscriptions';
      case OnboardingTutorial.coaches:
        return 'Coaches';
      case OnboardingTutorial.schedule:
        return 'Schedule';
      case OnboardingTutorial.pos:
        return 'Point of Sale';
      case OnboardingTutorial.sessions:
        return 'Training Sessions';
      case OnboardingTutorial.analytics:
        return 'Analytics';
      case OnboardingTutorial.insights:
        return 'AI Insights';
      case OnboardingTutorial.users:
        return 'User Management';
      case OnboardingTutorial.permissions:
        return 'Permissions';
      case OnboardingTutorial.branches:
        return 'Branches';
      case OnboardingTutorial.purchases:
        return 'Purchases';
      case OnboardingTutorial.accessControl:
        return 'Access Control';
      case OnboardingTutorial.security:
        return 'Security';
      case OnboardingTutorial.email:
        return 'Email Reports';
      case OnboardingTutorial.licensing:
        return 'Licensing';
      case OnboardingTutorial.mobileTrainee:
        return 'Trainee Home';
      case OnboardingTutorial.mobileTrainer:
        return 'Trainer Home';
    }
  }

  static String getTutorialNameAr(OnboardingTutorial tutorial) {
    switch (tutorial) {
      case OnboardingTutorial.dashboard:
        return 'لوحة التحكم';
      case OnboardingTutorial.members:
        return 'الأعضاء';
      case OnboardingTutorial.subscriptions:
        return 'الاشتراكات';
      case OnboardingTutorial.coaches:
        return 'المدربون';
      case OnboardingTutorial.schedule:
        return 'الجدول';
      case OnboardingTutorial.pos:
        return 'نقطة البيع';
      case OnboardingTutorial.sessions:
        return 'الجلسات التدريبية';
      case OnboardingTutorial.analytics:
        return 'التحليلات';
      case OnboardingTutorial.insights:
        return 'رؤى الذكاء الاصطناعي';
      case OnboardingTutorial.users:
        return 'إدارة المستخدمين';
      case OnboardingTutorial.permissions:
        return 'الصلاحيات';
      case OnboardingTutorial.branches:
        return 'الفروع';
      case OnboardingTutorial.purchases:
        return 'المشتريات';
      case OnboardingTutorial.accessControl:
        return 'التحكم بالوصول';
      case OnboardingTutorial.security:
        return 'الأمان';
      case OnboardingTutorial.email:
        return 'تقارير البريد';
      case OnboardingTutorial.licensing:
        return 'التراخيص';
      case OnboardingTutorial.mobileTrainee:
        return 'صفحة المتدرب';
      case OnboardingTutorial.mobileTrainer:
        return 'صفحة المدرب';
    }
  }

  // ─── DASHBOARD ───────────────────────────────────────────
  static const _dashboardSteps = [
    OnboardingStep(
      title: 'Welcome to Dashboard',
      titleAr: 'مرحباً بك في لوحة التحكم',
      description:
          'This is your command center! Here you can see at a glance: active members, total revenue, coaches, and license status. All data updates in real-time.',
      descriptionAr:
          'هذا هو مركز التحكم الخاص بك! هنا يمكنك رؤية الأعضاء النشطين وإجمالي الإيرادات والمدربين وحالة الترخيص. جميع البيانات تتحدث في الوقت الفعلي.',
      icon: Icons.dashboard_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'KPI Cards',
      titleAr: 'بطاقات المؤشرات',
      description:
          'These four cards show key metrics: Active Members, Coaches count, Revenue, and License status. They help you instantly understand your gym\'s health.',
      descriptionAr:
          'تعرض هذه البطاقات الأربع المؤشرات الرئيسية: الأعضاء النشطين وعدد المدربين والإيرادات وحالة الترخيص. تساعدك على فهم صحة نادي لياقتك فوراً.',
      icon: Icons.analytics_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Revenue & Branch Charts',
      titleAr: 'رسوم بيانية للإيرادات والفروع',
      description:
          'The line chart tracks your daily revenue over the past 7 days. The pie chart shows member distribution across branches. Use the branch filter to focus on specific locations.',
      descriptionAr:
          'تتبع الرسم البياني الخطي إيراداتك اليومية خلال آخر 7 أيام. يعرض الرسم الدائري توزيع الأعضاء عبر الفروع. استخدم فلتر التركيز على مواقع محددة.',
      icon: Icons.show_chart_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Recent Purchases Table',
      titleAr: 'جدول المشتريات الأخيرة',
      description:
          'See the last 8 transactions at the bottom. Each row shows item name, barcode, seller, amount, payment method, and date. Click any row for details.',
      descriptionAr:
          'شاهد آخر 8 معاملات في الأسفل. كل صف يعرض اسم المنتج والباركود والبائع والمبلغ وطريقة الدفع والتاريخ. انقر على أي صف للتفاصيل.',
      icon: Icons.table_chart_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Branch Filter',
      titleAr: 'فلتر الفروع',
      description:
          'Use the branch dropdown to filter all dashboard data by a specific branch. Super Admins and Developers can see "All Branches". Other roles see only their assigned branch.',
      descriptionAr:
          'استخدم قائمة الفروع لتصفية جميع بيانات لوحة التحكم حسب فرع معين. يمكن للمدير الأعلى والمطورين رؤية "جميع الفروع". الأدوار الأخرى ترى فقط الفرع المعين.',
      icon: Icons.filter_list_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── MEMBERS ─────────────────────────────────────────────
  static const _membersSteps = [
    OnboardingStep(
      title: 'Members Management',
      titleAr: 'إدارة الأعضاء',
      description:
          'Manage your entire member database here. Add new members, edit profiles, generate ID cards and QR codes, block or activate members.',
      descriptionAr:
          'أدر قاعدة بيانات الأعضاء بالكامل هنا. أضف أعضاء جدد وعدّل الملفات الشخصية وأنشئ بطاقات هوية وأكواد QR واحظر أو فعّل الأعضاء.',
      icon: Icons.people_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Add New Member',
      titleAr: 'إضافة عضو جديد',
      description:
          'Click the "+ Add" button to create a new member. Fill in their name, email, phone, select a branch and subscription plan, choose training categories, and upload a photo.',
      descriptionAr:
          'انقر على زر "+ إضافة" لإنشاء عضو جديد. املأ اسمه وبريده الإلكتروني ورقم هاتفه واختر الفرع وخطة الاشتراك واختر فئات التدرين وارفع صورة.',
      icon: Icons.person_add_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Member Actions',
      titleAr: 'إجراءات العضو',
      description:
          'Select a member row, then use these action buttons: Edit profile, View ID Card, Show QR Code, Block member, or Activate member. Each action opens a detailed dialog.',
      descriptionAr:
          'اختر صف عضو، ثم استخدم أزرار الإجراءات: تعديل الملف الشخصي، عرض بطاقة الهوية، إظهار كود QR، حظر العضو، أو تفعيل العضو. كل إجراء يفتح نافذة تفصيلية.',
      icon: Icons.touch_app_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Export & Reports',
      titleAr: 'تصدير وتقارير',
      description:
          'Use the Export Bar to download member data as Excel, PDF, or CSV. Filter by branch using the dropdown. The status filter shows total vs active counts.',
      descriptionAr:
          'استخدم شريط التصدير لتنزيل بيانات الأعضاء كملف Excel أو PDF أو CSV. صفي حسب الفرع باستخدام القائمة المنسدلة. فلتر الحالة يعرض العدد الكلي مقابل النشط.',
      icon: Icons.download_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Member Table',
      titleAr: 'جدول الأعضاء',
      description:
          'The table shows all members with their ID, name, email, branch, training category, plan, and status. Click any row to select it for editing or other actions.',
      descriptionAr:
          'يعرض الجدول جميع الأعضاء مع رقم الهوية والاسم والبريد الإلكتروني والbranch وفئة التدريب والخطة والحالة. انقر على أي صف لتحديده للتعديل أو إجراءات أخرى.',
      icon: Icons.table_rows_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── SUBSCRIPTIONS ───────────────────────────────────────
  static const _subscriptionsSteps = [
    OnboardingStep(
      title: 'Subscription Plans',
      titleAr: 'خطط الاشتراك',
      description:
          'Create and manage subscription plans for your gym. Plans can be monthly, quarterly, or annual. Each plan has a name, price, features list, and duration.',
      descriptionAr:
          'أنشئ وأدر خطط الاشتراك لنادي لياقتك. يمكن أن تكون الخطط شهرية أو ربع سنوية أو سنوية. كل خطة لها اسم وسعر وقائمة ميزات ومدة.',
      icon: Icons.card_membership_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Add a New Plan',
      titleAr: 'إضافة خطة جديدة',
      description:
          'Click "+ Add Plan" to create a new subscription tier. Enter the plan name, select type (monthly/annual/quarterly), set the price, and add features one by one.',
      descriptionAr:
          'انقر على "+ إضافة خطة" لإنشاء طبقة اشتراك جديدة. أدخل اسم الخطة ونوعها (شهري/سنوي/ربع سنوي) وعيّن السعر وأضف الميزات واحدة تلو الأخرى.',
      icon: Icons.add_circle_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Edit Plans',
      titleAr: 'تعديل الخطط',
      description:
          'Click on any plan card or use "Edit Plan" to modify pricing, features, or duration. Changes apply to new subscriptions immediately. Existing members keep their current plan.',
      descriptionAr:
          'انقر على أي بطاقة خطة أو استخدم "تعديل الخطة" لتعديل التسعير أو الميزات أو المدة. تنطبق التغييرات على الاشتراكات الجديدة فوراً. يحتفظ الأعضاء الحاليون بخطتهم الحالية.',
      icon: Icons.edit_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Plan Features',
      titleAr: 'ميزات الخطة',
      description:
          'Add features to each plan like "Unlimited Access", "Personal Training", "Locker Room". Features display on the plan card with checkmarks. Click the + button to add new features.',
      descriptionAr:
          'أضف ميزات لكل خطة مثل "وصول غير محدود" و"تدريب شخصي" و"غرفة خزائن". تظهر الميزات على بطاقة الخطة بعلامات صح. انقر على زر + لإضافة ميزات جديدة.',
      icon: Icons.check_circle_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── COACHES ─────────────────────────────────────────────
  static const _coachesSteps = [
    OnboardingStep(
      title: 'Coach Directory',
      titleAr: 'دليل المدربين',
      description:
          'View and manage all your coaching staff. Each coach card shows their name, specialization, branch, star rating, certifications, and client count.',
      descriptionAr:
          'عرض وإدارة جميع طاقم التدريب. كل بطاقة مدرب تظهر اسمه وتخصصه وفرعه وتقييم النجوم والشهادات وعدد العملاء.',
      icon: Icons.fitness_center_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Add a Coach',
      titleAr: 'إضافة مدرب',
      description:
          'Click "+ Add Coach" to register a new coach. Enter their name, specialization, email, and assign them to a branch. They\'ll appear in the directory immediately.',
      descriptionAr:
          'انقر على "+ إضافة مدرب" لتسجيل مدرب جديد. أدخل اسمه وتخصصه وبريده الإلكتروني وعيّنه لفرع. سيظهر في الدليل فوراً.',
      icon: Icons.person_add_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Edit Coach Details',
      titleAr: 'تعديل تفاصيل المدرب',
      description:
          'Click on a coach card to edit their details. You can update their rating using the slider, add/remove certifications, and change their branch assignment.',
      descriptionAr:
          'انقر على بطاقة المدرب لتعديل تفاصيله. يمكنك تحديث تقييمه باستخدام شريط التمرير وإضافة/إزالة الشهادات وتغيير تعيين الفرع.',
      icon: Icons.star_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Export Coach Data',
      titleAr: 'تصدير بيانات المدربين',
      description:
          'Use the Export Bar to download coach data. Export as Excel, PDF, or CSV format. Filter by branch to export coaches from specific locations.',
      descriptionAr:
          'استخدم شريط التصدير لتنزيل بيانات المدربين. صدر بصيغة Excel أو PDF أو CSV. صفي حسب الفرع لتصدير مدربين من مواقع محددة.',
      icon: Icons.download_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── SCHEDULE ────────────────────────────────────────────
  static const _scheduleSteps = [
    OnboardingStep(
      title: 'Training Schedule',
      titleAr: 'جدول التدريب',
      description:
          'Set up and manage class schedules across your branches. Use the calendar to navigate between weeks and days. Sessions show as dots on calendar dates.',
      descriptionAr:
          'قم بإعداد وإدارة جداول الحصص عبر فروعك. استخدم التقويم للتنقل بين الأسابيع والأيام. تظهر الجلسات كنقاط على تواريخ التقويم.',
      icon: Icons.calendar_view_week_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Add Sessions',
      titleAr: 'إضافة جلسات',
      description:
          'Click "+ Add Session" to create a new class. Enter the class name, coach, day of week, start time, duration, capacity, and assign a branch.',
      descriptionAr:
          'انقر على "+ إضافة جلسة" لإنشاء حصة جديدة. أدخل اسم الحصة والمدرب ويوم الأسبوع ووقت البداية والمدة والسعة وعيّن فرعاً.',
      icon: Icons.add_circle_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Calendar Navigation',
      titleAr: 'التنقل في التقويم',
      description:
          'Click any date on the calendar to see sessions for that day. Use the format toggle to switch between week and month view. Blue dots indicate days with sessions.',
      descriptionAr:
          'انقر على أي تاريخ في التقويم لرؤية جلسات ذلك اليوم. استخدم زر التنسيق للتبديل بين عرض الأسبوع والشهر. النقاط الزرقاء تشير إلى الأيام التي بها جلسات.',
      icon: Icons.date_range_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Edit & Delete',
      titleAr: 'تعديل وحذف',
      description:
          'Select a session in the table, then click "Edit" to modify details or "Delete" to remove it. Always select a row first before using these buttons.',
      descriptionAr:
          'اختر جلسة في الجدول، ثم انقر على "تعديل" لتعديل التفاصيل أو "حذف" لإزالتها. اختر صف أولاً قبل استخدام هذه الأزرار.',
      icon: Icons.edit_calendar_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── POS ─────────────────────────────────────────────────
  static const _posSteps = [
    OnboardingStep(
      title: 'Point of Sale',
      titleAr: 'نقطة البيع',
      description:
          'Process sales and transactions quickly. Search for a member, select products, manage the cart, apply discounts, and complete the sale in one screen.',
      descriptionAr:
          'معالجة المبيعات والمعاملات بسرعة. ابحث عن عضو واختر المنتجات وأدر السلة وطبّق الخصومات وأكمل البيع في شاشة واحدة.',
      icon: Icons.point_of_sale_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Member Lookup',
      titleAr: 'البحث عن عضو',
      description:
          'Enter a member ID, phone number, or email in the search field and click "Search" to find the customer. Their profile will appear with name and plan.',
      descriptionAr:
          'أدخل رقم الهوية أو رقم الهاتف أو البريد الإلكتروني في حقل البحث وانقر على "بحث" لإيجاد العميل. ستظهر ملفه الشخصي بالاسم والخطة.',
      icon: Icons.person_search_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Product Grid',
      titleAr: 'شبكة المنتجات',
      description:
          'Browse available products in the grid. Each card shows the product name, price, and stock level. Click "Add" to add items to the cart. You can also scan barcodes.',
      descriptionAr:
          'تصفح المنتجات المتاحة في الشبكة. كل بطاقة تظهر اسم المنتج والسعر ومستوى المخزون. انقر على "إضافة" لإضافة العناصر للسلة. يمكنك أيضاً مسح الباركود.',
      icon: Icons.inventory_2_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Cart & Checkout',
      titleAr: 'سلة ودفع',
      description:
          'The right panel shows your cart. Adjust quantities, apply discounts, and see the total. When ready, click "Complete Sale" to process the transaction.',
      descriptionAr:
          'اللوحة اليمنى تظهر سلتك. عدّل الكميات وطبّق الخصومات وشاهد الإجمالي. عند الجاهزية، انقر على "إتمام البيع" لمعالجة المعاملة.',
      icon: Icons.shopping_cart_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Barcode Scanner',
      titleAr: 'ماسح الباركود',
      description:
          'Use the barcode input field to quickly add products by scanning or typing the barcode number. Press Enter or click "Add" to process.',
      descriptionAr:
          'استخدم حقل الباركود لإضافة المنتجات بسرعة عن طريق المسح أو كتابة رقم الباركود. اضغط Enter أو انقر على "إضافة" للمعالجة.',
      icon: Icons.qr_code_scanner_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── SESSIONS ────────────────────────────────────────────
  static const _sessionsSteps = [
    OnboardingStep(
      title: 'Training Sessions',
      titleAr: 'الجلسات التدريبية',
      description:
          'Track member check-ins and check-outs in real-time. See active sessions, duration, and manage attendance. Each session card shows status and timing details.',
      descriptionAr:
          'تتبع تسجيلات دخول وخروج الأعضاء في الوقت الفعلي. شاهد الجلسات النشطة والمدة وأدر الحضور. كل بطاقة جلسة تظهر الحالة وتفاصيل التوقيت.',
      icon: Icons.access_time_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Branch Selection',
      titleAr: 'اختيار الفرع',
      description:
          'Select a branch from the dropdown to filter sessions. Only sessions for the selected branch will be shown. Click "Refresh" to reload the latest data.',
      descriptionAr:
          'اختر فرعاً من القائمة المنسدلة لتصفية الجلسات. ستظهر فقط جلسات الفرع المحدد. انقر على "تحديث" لإعادة تحميل أحدث بيانات.',
      icon: Icons.location_on_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Session Actions',
      titleAr: 'إجراءات الجلسة',
      description:
          'For active sessions, click "Check Out" to record a member leaving, or "Cancel" to end the session early. Status badges show green for active and pink for completed.',
      descriptionAr:
          'للجلسات النشطة، انقر على "تسجيل خروج" لتسجيل رحيل عضو، أو "إلغاء" لإنهاء الجلسة مبكراً. شارات الحالة تظهر باللون الأخضر للنشطة والوردي للمكتملة.',
      icon: Icons.touch_app_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── ANALYTICS ───────────────────────────────────────────
  static const _analyticsSteps = [
    OnboardingStep(
      title: 'Analytics Dashboard',
      titleAr: 'لوحة التحليلات',
      description:
          'Dive deep into your gym\'s performance metrics. View member counts, revenue, transactions, average spend per member, and coach performance all in one place.',
      descriptionAr:
          'تعمّق في مقاييس أداء نادي لياقتك. شاهد عدد الأعضاء والإيرادات والمعاملات والمتوسط المنفق لكل عضو وأداء المدربين في مكان واحد.',
      icon: Icons.analytics_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Member Segments',
      titleAr: 'شرائح الأعضاء',
      description:
          'The pie chart breaks down members by subscription tier: Premium, Standard, and Casual. This helps you understand your membership mix and plan marketing.',
      descriptionAr:
          'يقسم الرسم الدائري الأعضاء حسب طبقة الاشتراك: مميز وقياسي وعادي. يساعدك هذا على فهم مزيج عضويتك وتخطيط التسويق.',
      icon: Icons.pie_chart_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Branch Distribution',
      titleAr: 'توزيع الفروع',
      description:
          'The bar chart shows member counts per branch. Use the branch filter in the header to focus on specific locations. Compare branch performance at a glance.',
      descriptionAr:
          'يعرض الرسم الشريطي عدد الأعضاء لكل فرع. استخدم فلتر الفروع في الرأس للتركيز على مواقع محددة. قارن أداء الفروع بنظرة واحدة.',
      icon: Icons.bar_chart_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Training Categories',
      titleAr: 'فئات التدريب',
      description:
          'Horizontal bars show the popularity of training categories. Use this data to allocate resources, schedule popular classes, and plan new offerings.',
      descriptionAr:
          'تعرض الأشرطة الأفقية شعبية فئات التدريب. استخدم هذه البيانات لتخصيص الموارد وجدولة الحصص الشعبية وتخطيط عروض جديدة.',
      icon: Icons.fitness_center_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── INSIGHTS ────────────────────────────────────────────
  static const _insightsSteps = [
    OnboardingStep(
      title: 'AI Insights',
      titleAr: 'رؤى الذكاء الاصطناعي',
      description:
          'AI-powered recommendations to boost retention and revenue. Each insight includes a confidence score and suggested action. Tap any insight for details.',
      descriptionAr:
          'توصيات مدعومة بالذكاء الاصطناعي لتعزيز الاحتفاظ والإيرادات. كل رؤية تتضمن نتيجة ثقة وإجراء مقترحاً. انقر على أي رؤية للتفاصيل.',
      icon: Icons.psychology_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Active Insights',
      titleAr: 'الرؤى النشطة',
      description:
          'See personalized insights for specific members: nutrition adjustments, training plan changes, and retention risk alerts. Each insight shows a confidence percentage.',
      descriptionAr:
          'شاهد الرؤى الشخصية لأعضاء محددين: تعديلات التغذية وتغييرات خطة التدريب وتنبيهات مخاطر الاحتفاظ. كل رؤية تظهر نسبة الثقة.',
      icon: Icons.auto_awesome_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Model Performance',
      titleAr: 'أداء النموذج',
      description:
          'Track how well each AI model is performing: Churn Prediction (93%), Purchase Propensity (88%), Training Response (79%), and Injury Risk (75%).',
      descriptionAr:
          'تتبع أداء كل نموذج ذكاء اصطناعي: التنبؤ بالانسحاب (93%)، ميل الشراء (88%)، استجابة التدريب (79%)، وخطر الإصابة (75%).',
      icon: Icons.memory_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Actionable KPIs',
      titleAr: 'مؤشرات قابلة للتنفيذ',
      description:
          'The top KPIs show total insights generated, how many were acted upon, members retained through AI, and revenue attributed to AI recommendations.',
      descriptionAr:
          'تعرض المؤشرات الرئيسية إجمالي الرؤى المولدة وعدد ما تم تنفيذه والأعضاء المحتفظ بهم عبر الذكاء الاصطناعي والإيرادات الناتجة عن توصيات الذكاء الاصطناعي.',
      icon: Icons.speed_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── USERS ───────────────────────────────────────────────
  static const _usersSteps = [
    OnboardingStep(
      title: 'User Management',
      titleAr: 'إدارة المستخدمين',
      description:
          'Manage all system users: admins, receptionists, trainers, and clients. Control access levels, assign branches, and manage user accounts.',
      descriptionAr:
          'أدر جميع مستخدمي النظام: المديرين والاستقبال والمدربين والعملاء. تحكم في مستويات الوصول وعيّن الفروع وأدر حسابات المستخدمين.',
      icon: Icons.manage_accounts_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Add New User',
      titleAr: 'إضافة مستخدم جديد',
      description:
          'Click "+ Add User" to create an account. Set username, full name, email, password, role (developer/super_admin/admin/receptionist/trainer/client), and assign a branch.',
      descriptionAr:
          'انقر على "+ إضافة مستخدم" لإنشاء حساب. عيّن اسم المستخدم والاسم الكامل والبريد الإلكتروني وكلمة المرور والدور وعيّن فرعاً.',
      icon: Icons.person_add_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'User Roles',
      titleAr: 'أدوار المستخدمين',
      description:
          'Each role has different permissions: Developer (full access), Super Admin (all features), Admin (management), Receptionist (front desk), Trainer (coaching), Client (limited).',
      descriptionAr:
          'لكل دور صلاحيات مختلفة: المطور (وصول كامل)، المدير الأعلى (جميع الميزات)، مدير (إدارة)، استقبال (مكتب استقبال)، مدرب (تدريب)، عميل (محدود).',
      icon: Icons.admin_panel_settings_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Edit & Toggle Users',
      titleAr: 'تعديل وتفعيل المستخدمين',
      description:
          'Select a user and click "Edit" to modify their details, or "Toggle Active" to enable/disable their account. You can also reset passwords and change roles.',
      descriptionAr:
          'اختر مستخدماً وانقر على "تعديل" لتعديل تفاصيله، أو "تفعيل/تعطيل" لتمكين/تعطيل حسابه. يمكنك أيضاً إعادة تعيين كلمات المرور وتغيير الأدوار.',
      icon: Icons.toggle_on_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── PERMISSIONS ─────────────────────────────────────────
  static const _permissionsSteps = [
    OnboardingStep(
      title: 'Permission Management',
      titleAr: 'إدارة الصلاحيات',
      description:
          'Fine-grained access control for each user. Grant or revoke specific permissions per user. Only admins with "Can Manage Permissions" can access this screen.',
      descriptionAr:
          'تحكم في الوصول الدقيق لكل مستخدم. منح أو إلغاء صلاحيات محددة لكل مستخدم. فقط المديرون الذين يملكون "إدارة الصلاحيات" يمكنهم الوصول إلى هذه الشاشة.',
      icon: Icons.vpn_key_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'User List',
      titleAr: 'قائمة المستخدمين',
      description:
          'See all system users with their role and branch. Click the settings icon on any user card to open their permission manager dialog.',
      descriptionAr:
          'شاهد جميع مستخدمي النظام مع دورهم وفرعهم. انقر على أيقونة الإعدادات على بطاقة مستخدم لإدارة صلاحياته.',
      icon: Icons.settings_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Toggle Permissions',
      titleAr: 'تبديل الصلاحيات',
      description:
          'In the permission dialog, permissions are grouped by category. Check/uncheck each permission to grant or revoke access. Changes take effect immediately.',
      descriptionAr:
          'في نافذة الصلاحيات، يتم تجميع الصلاحيات حسب الفئة. حدد/إلغاء تحديد كل صلاحية لمنح أو إلغاء الوصول. تنطبق التغييرات فوراً.',
      icon: Icons.check_box_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── BRANCHES ────────────────────────────────────────────
  static const _branchesSteps = [
    OnboardingStep(
      title: 'Branch Management',
      titleAr: 'إدارة الفروع',
      description:
          'Add and manage all your gym locations. Each branch has a name, location, address, contact info, and active status. Branches appear throughout the system.',
      descriptionAr:
          'أضف وأدر جميع مواقع نادي لياقتك. لكل فرع اسم وموقع وعنوان ومعلومات اتصال وحالة نشطة. تظهر الفروع في جميع أنحاء النظام.',
      icon: Icons.location_city_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Add Branch',
      titleAr: 'إضافة فرع',
      description:
          'Click "Add Branch" in the top-right corner. Fill in the branch name, location, address, phone, and email. Required fields are name and location.',
      descriptionAr:
          'انقر على "إضافة فرع" في الزاوية العلوية اليمنى. املأ اسم الفرع والموقع والعنوان والهاتف والبريد الإلكتروني. الحقول المطلوبة هي الاسم والموقع.',
      icon: Icons.add_location_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Branch Actions',
      titleAr: 'إجراءات الفرع',
      description:
          'On each branch card: click Edit to modify details, the toggle button to activate/deactivate, or Delete to remove the branch permanently.',
      descriptionAr:
          'على كل بطاقة فرع: انقر على تعديل لتعديل التفاصيل، أو زر التبديل لتفعيل/تعطيل، أو حذف لإزالة الفرع نهائياً.',
      icon: Icons.touch_app_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── PURCHASES ───────────────────────────────────────────
  static const _purchasesSteps = [
    OnboardingStep(
      title: 'Purchase Records',
      titleAr: 'سجلات المشتريات',
      description:
          'Track all product sales and transactions. View revenue, items sold, payment method breakdowns. Every sale generates a unique barcode for tracking.',
      descriptionAr:
          'تتبع جميع مبيعات المنتجات والمعاملات. شاهد الإيرادات والمنتجات المباعة وتفصيل طرق الدفع. كل عملية بيع تولّد باركود فريدة للتتبع.',
      icon: Icons.shopping_bag_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Barcode Scanner',
      titleAr: 'ماسح الباركود',
      description:
          'Use the camera button or type a barcode to look up items instantly. Scan a member barcode to see their info, or a purchase barcode to see transaction details.',
      descriptionAr:
          'استخدم زر الكاميرا أو اكتب باركود للبحث عن العناصر فوراً. امسح باركود عضو لرؤية معلوماته، أو باركود مشتريات لرؤية تفاصيل المعاملة.',
      icon: Icons.qr_code_scanner_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Record New Sales',
      titleAr: 'تسجيل مبيعات جديدة',
      description:
          'Click "+ New Sale" to record a transaction. Select the member, enter item details, price, quantity, seller, and payment method. A barcode is auto-generated.',
      descriptionAr:
          'انقر على "+ بيع جديد" لتسجيل معاملة. اختر العضو وأدخل تفاصيل المنتج والسعر والكمية وبائع وطريقة الدفع. يتم إنشاء الباركود تلقائياً.',
      icon: Icons.add_shopping_cart_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Upsell Services',
      titleAr: 'خدمات القيمة المضافة',
      description:
          'Click "Services" to manage upsell services like recovery, wellness, and nutrition consultations. These can be sold alongside products at the POS.',
      descriptionAr:
          'انقر على "الخدمات" لإدارة خدمات القيمة المضافة مثل الاسترخاء والعافية والاستشارات الغذائية. يمكن بيعها مع المنتجات في نقطة البيع.',
      icon: Icons.miscellaneous_services_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── ACCESS CONTROL ──────────────────────────────────────
  static const _accessControlSteps = [
    OnboardingStep(
      title: 'Access Control',
      titleAr: 'التحكم بالوصول',
      description:
          'View role definitions and their assigned permissions. Each role has a specific set of permissions that control what features users can access.',
      descriptionAr:
          'شاهد تعريفات الأدوار وصلاحياتها المعينة. لكل دور مجموعة محددة من الصلاحيات التي تتحكم في الميزات التي يمكن للمستخدمين الوصول إليها.',
      icon: Icons.lock_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Role Cards',
      titleAr: 'بطاقات الأدوار',
      description:
          'Each card shows a role name, icon, description, and list of granted permissions. Roles include: Developer, Super Admin, Admin, Receptionist, Trainer, and Client.',
      descriptionAr:
          'كل بطاقة تظهر اسم الدور والأيقونة والوصف وقائمة الصلاحيات الممنوحة. الأدوار تشمل: مطور، مدير أعلى، مدير، استقبال، مدرب، وعميل.',
      icon: Icons.vpn_key_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Permission Levels',
      titleAr: 'مستويات الصلاحيات',
      description:
          'Higher roles inherit permissions from lower roles. Developer has full system access. Client has the most limited access. Use the Permissions screen for fine-grained control.',
      descriptionAr:
          'توارث الأدوار الأعلى الصلاحيات من الأدوار الأقل. المطور له وصول كامل للنظام. العميل له أضيق نطاق وصول. استخدم شاشة الصلاحيات للتحكم الدقيق.',
      icon: Icons.security_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── SECURITY ────────────────────────────────────────────
  static const _securitySteps = [
    OnboardingStep(
      title: 'Security Settings',
      titleAr: 'إعدادات الأمان',
      description:
          'Your gym data is protected with enterprise-grade security. AES-256 encryption at rest, TLS 1.3 in transit, and role-based access control.',
      descriptionAr:
          'بيانات نادي لياقتك محمية بأمان على مستوى المؤسسات. تشفير AES-256 و TLS 1.3 أثناء النقل والتحكم بالوصول القائم على الأدوار.',
      icon: Icons.shield_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Backup & Restore',
      titleAr: 'نسخ احتياطي واستعادة',
      description:
          'Create encrypted backups of your database with a password. Backups are AES-256 encrypted. Use the Restore feature to recover from a previous backup.',
      descriptionAr:
          'أنشئ نسخاً احتياطية مشفرة من قاعدة بياناتك بكلمة مرور. النسخ الاحتياطية مشفرة بـ AES-256. استخدم ميزة الاستعادة للتعافي من نسخة احتياطية سابقة.',
      icon: Icons.cloud_sync_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Audit Log',
      titleAr: 'سجل التدقيق',
      description:
          'Track all system actions with timestamps and user IDs. Search and filter the audit log to investigate suspicious activity. Only developers can view the full log.',
      descriptionAr:
          'تتبع جميع إجراءات النظام مع الطوابع الزمنية ومعرّفات المستخدمين. ابحث وصفي سجل التدقيق للتحقيق في النشاط المشبوه. فقط المطورون يمكنهم رؤية السجل الكامل.',
      icon: Icons.fact_check_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── EMAIL ───────────────────────────────────────────────
  static const _emailSteps = [
    OnboardingStep(
      title: 'Email Reports',
      titleAr: 'تقارير البريد الإلكتروني',
      description:
          'Send automated or manual reports via email using Resend API. Configure the sender, add recipients, schedule reports, and track sent emails.',
      descriptionAr:
          'أرسل تقارير آلية أو يدوية عبر البريد الإلكتروني باستخدام Resend API. قم بتكوين المرسل وأضف المستلمين وجدّل التقارير وتتبع الرسائل المرسلة.',
      icon: Icons.mail_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Configure Resend',
      titleAr: 'تكوين Resend',
      description:
          'Click "Gmail Config" to set up your Resend API key, sender email, and sender name. Use "onboarding@resend.dev" for testing, or your verified domain for production.',
      descriptionAr:
          'انقر على "تكوين البريد" لإعداد مفتاح Resend API وبريد المرسل واسم المرسل. استخدم "onboarding@resend.dev" للاختبار، أو نطاقك الموثق للإنتاج.',
      icon: Icons.vpn_key_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Manage Recipients',
      titleAr: 'إدارة المستلمين',
      description:
          'Add email recipients with their role (owner/admin/manager/viewer). Recipients receive scheduled and on-demand reports. View all recipients in the table.',
      descriptionAr:
          'أضف مستلمي البريد الإلكتروني مع دورهم (مالك/مدير/مشرف/مشاهد). يتلقى المستلمون التقارير المجدولة والطلبية. شاهد جميع المستلمين في الجدول.',
      icon: Icons.contact_mail_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Send Reports',
      titleAr: 'إرسال التقارير',
      description:
          'Click "Send Now" to manually send a report. Choose report type (sales/members/financial) and recipient. You can also schedule recurring reports.',
      descriptionAr:
          'انقر على "إرسال الآن" لإرسال تقرير يدوياً. اختر نوع التقرير (مبيعات/أعضاء/مالي) والمستلم. يمكنك أيضاً جدولة تقارير دورية.',
      icon: Icons.send_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── LICENSING ───────────────────────────────────────────
  static const _licensingSteps = [
    OnboardingStep(
      title: 'Software Licensing',
      titleAr: 'تراخيص البرنامج',
      description:
          'Manage your FitnessCenter license. View license status, organization, expiry date, and whether it\'s a trial. License history shows all past licenses.',
      descriptionAr:
          'أدر ترخيص FitnessCenter. شاهد حالة الترخيص والمنظمة وتاريخ الانتهاء وما إذا كان تجريبياً. يعرض سجل التراخيص جميع التراخيص السابقة.',
      icon: Icons.verified_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'License Status',
      titleAr: 'حالة الترخيص',
      description:
          'The KPI cards show your current license status, organization name, expiry date, and trial status. A missing or expired license may limit features.',
      descriptionAr:
          'تعرض بطاقات المؤشرات حالة الترخيص الحالي واسم المنظمة وتاريخ الانتهاء وحالة التجربة. الترخيص المفقود أو منتهي الصلاحية قد يقييد الميزات.',
      icon: Icons.check_circle_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── MOBILE TRAINEE ─────────────────────────────────────
  static const _mobileTraineeSteps = [
    OnboardingStep(
      title: 'Trainee Home',
      titleAr: 'صفحة المتدرب',
      description:
          'Your mobile home screen! See your greeting, check-in status, subscription info, and quick actions. Pull down to refresh all data.',
      descriptionAr:
          'شاشة.home المحمولة! شاهد تحيةك وحالة تسجيل الدخول ومعلومات الاشتراك والإجراءات السريعة. اسحب للأسفل لتحديث جميع البيانات.',
      icon: Icons.home_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Check In / Check Out',
      titleAr: 'تسجيل دخول / خروج',
      description:
          'Tap "دخول" (Check In) when you arrive at the gym, and "خروج" (Check Out) when leaving. This tracks your attendance and workout duration.',
      descriptionAr:
          'انقر على "دخول" عند وصولك للنادي، و"خروج" عند المغادرة. هذا يتبع حضورك ومدة تمرينك.',
      icon: Icons.login_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Quick Actions',
      titleAr: 'إجراءات سريعة',
      description:
          'Four quick action buttons: Today\'s Workout, My Programs, Nutrition, and Request Coach. Tap any to navigate to that feature instantly.',
      descriptionAr:
          'أربعة أزرار إجراءات سريعة: تمرين اليوم، برامجي، التغذية، وطلب مدرب. انقر على أي منها للانتقال إلى تلك الميزة فوراً.',
      icon: Icons.flash_on_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Activity Stats',
      titleAr: 'إحصائيات النشاط',
      description:
          'See your monthly stats: workouts completed, training hours, calories burned, and attendance days. Track your progress over time.',
      descriptionAr:
          'شاهد إحصائياتك الشهرية: التمارين المكتملة وساعات التدريب والسعرات المحروقة وأيام الحضور. تتبع تقدمك بمرور الوقت.',
      icon: Icons.bar_chart_rounded,
      position: OnboardingPosition.center,
    ),
  ];

  // ─── MOBILE TRAINER ─────────────────────────────────────
  static const _mobileTrainerSteps = [
    OnboardingStep(
      title: 'Trainer Home',
      titleAr: 'صفحة المدرب',
      description:
          'Your trainer dashboard on mobile! View your stats, pending help requests, subscriber count, and quick access to coaching tools.',
      descriptionAr:
          'لوحة تحكم المدرب على المحمول! شاهد إحصائياتك وطلبات المساعدة المعلقة وعدد المشتركين والوصول السريع لأدوات التدريب.',
      icon: Icons.home_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Subscriber Management',
      titleAr: 'إدارة المشتركين',
      description:
          'View all your subscribers, their workout progress, and subscription status. Tap "Manage Subscribers" to see detailed information.',
      descriptionAr:
          'شاهد جميع مشتركينك وتقدمهم في التمرين وحالة اشتراكهم. انقر على "إدارة المشتركين" لرؤية معلومات تفصيلية.',
      icon: Icons.people_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Help Requests',
      titleAr: 'طلبات المساعدة',
      description:
          'View and respond to help requests from your subscribers. The badge shows pending requests count. Tap to open and address each request.',
      descriptionAr:
          'شاهد ورد على طلبات المساعدة من مشتركينك. تظهر الشارة عدد الطلبات المعلقة. انقر لفتح ومعالجة كل طلب.',
      icon: Icons.support_agent_rounded,
      position: OnboardingPosition.center,
    ),
    OnboardingStep(
      title: 'Workout Templates',
      titleAr: 'قوالب التمارين',
      description:
          'Create and manage workout templates for your subscribers. Design programs, assign exercises, and track completion rates.',
      descriptionAr:
          'أنشئ وأدر قوالب التمارين لمشتركينك. صمم البرامج وعيّن التمارين وتتبع معدلات الإنجاز.',
      icon: Icons.fitness_center_rounded,
      position: OnboardingPosition.center,
    ),
  ];
}
