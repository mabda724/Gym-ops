import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Language provider
final languageProvider = StateProvider<Locale>((ref) => const Locale('en'));

class AppLocalizations {
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  final Locale locale;

  AppLocalizations(this.locale);

  bool get isArabic => locale.languageCode == 'ar';

  // Common
  String get dashboard => _get('dashboard');
  String get members => _get('members');
  String get subscriptions => _get('subscriptions');
  String get coaches => _get('coaches');
  String get schedule => _get('schedule');
  String get purchases => _get('purchases');
  String get analytics => _get('analytics');
  String get insights => _get('insights');
  String get users => _get('users');
  String get licensing => _get('licensing');
  String get access => _get('access');
  String get security => _get('security');
  String get email => _get('email');

  // Actions
  String get add => _get('add');
  String get edit => _get('edit');
  String get delete => _get('delete');
  String get save => _get('save');
  String get cancel => _get('cancel');
  String get search => _get('search');
  String get filter => _get('filter');
  String get export => _get('export');
  String get refresh => _get('refresh');

  // Status
  String get active => _get('active');
  String get inactive => _get('inactive');
  String get loading => _get('loading');
  String get error => _get('error');
  String get success => _get('success');

  // Auth
  String get login => _get('login');
  String get logout => _get('logout');
  String get username => _get('username');
  String get password => _get('password');
  String get welcome => _get('welcome');

  // Mobile - Common
  String get home => _get('home');
  String get workouts => _get('workouts');
  String get attendance => _get('attendance');
  String get statistics => _get('statistics');
  String get profile => _get('profile');
  String get myTrainees => _get('myTrainees');
  String get classes => _get('classes');

  // Mobile - Sessions
  String get sessions => _get('sessions');
  String get bookSession => _get('bookSession');
  String get selectTrainer => _get('selectTrainer');
  String get selectDate => _get('selectDate');
  String get selectTime => _get('selectTime');
  String get upcomingSessions => _get('upcomingSessions');
  String get noSessions => _get('noSessions');

  // Mobile - Home Activity
  String get homeActivity => _get('homeActivity');
  String get addActivity => _get('addActivity');
  String get activityType => _get('activityType');
  String get activityName => _get('activityName');
  String get duration => _get('duration');
  String get notes => _get('notes');
  String get recentActivities => _get('recentActivities');

  // Mobile - Trainer
  String get schedule => _get('schedule');
  String get programs => _get('programs');
  String get tips => _get('tips');
  String get reviews => _get('reviews');
  String get createProgram => _get('createProgram');
  String get createTip => _get('createTip');
  String get todaySessions => _get('todaySessions');
  String get upcoming => _get('upcoming');

  // Mobile - Developer
  String get developer => _get('developer');
  String get licenses => _get('licenses');
  String get branches => _get('branches');
  String get backup => _get('backup');
  String get auditLog => _get('auditLog');
  String get support => _get('support');
  String get generateLicense => _get('generateLicense');
  String get addBranch => _get('addBranch');

  String _get(String key) {
    final translations = _translations[locale.languageCode];
    return translations?[key] ?? key;
  }

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'dashboard': 'Dashboard',
      'members': 'Members',
      'subscriptions': 'Subscriptions',
      'coaches': 'Coaches',
      'schedule': 'Schedule',
      'purchases': 'Purchases',
      'analytics': 'Analytics',
      'insights': 'AI Insights',
      'users': 'Users',
      'licensing': 'License',
      'access': 'Access Control',
      'security': 'Security',
      'email': 'Email Reports',
      'add': 'Add',
      'edit': 'Edit',
      'delete': 'Delete',
      'save': 'Save',
      'cancel': 'Cancel',
      'search': 'Search',
      'filter': 'Filter',
      'export': 'Export',
      'refresh': 'Refresh',
      'active': 'Active',
      'inactive': 'Inactive',
      'loading': 'Loading...',
      'error': 'Error',
      'success': 'Success',
      'login': 'Login',
      'logout': 'Logout',
      'username': 'Username',
      'password': 'Password',
      'welcome': 'Welcome',
      // Mobile - Common
      'home': 'Home',
      'workouts': 'Workouts',
      'attendance': 'Attendance',
      'statistics': 'Statistics',
      'profile': 'Profile',
      'myTrainees': 'My Trainees',
      'classes': 'Classes',
      // Mobile - Sessions
      'sessions': 'Sessions',
      'bookSession': 'Book Session',
      'selectTrainer': 'Select Trainer',
      'selectDate': 'Select Date',
      'selectTime': 'Select Time',
      'upcomingSessions': 'Upcoming Sessions',
      'noSessions': 'No sessions scheduled',
      // Mobile - Home Activity
      'homeActivity': 'Home Activity',
      'addActivity': 'Add Activity',
      'activityType': 'Activity Type',
      'activityName': 'Activity Name',
      'duration': 'Duration',
      'notes': 'Notes',
      'recentActivities': 'Recent Activities',
      // Mobile - Trainer
      'schedule': 'Schedule',
      'programs': 'Programs',
      'tips': 'Tips',
      'reviews': 'Reviews',
      'createProgram': 'Create Program',
      'createTip': 'Create Tip',
      'todaySessions': 'Today\'s Sessions',
      'upcoming': 'Upcoming',
      // Mobile - Developer
      'developer': 'Developer',
      'licenses': 'Licenses',
      'branches': 'Branches',
      'backup': 'Backup',
      'auditLog': 'Audit Log',
      'support': 'Support',
      'generateLicense': 'Generate License',
      'addBranch': 'Add Branch',
    },
    'ar': {
      'dashboard': 'لوحة التحكم',
      'members': 'الأعضاء',
      'subscriptions': 'الاشتراكات',
      'coaches': 'المدربين',
      'schedule': 'الجدول',
      'purchases': 'المشتريات',
      'analytics': 'التحليلات',
      'insights': 'رؤى الذكاء الاصطناعي',
      'users': 'المستخدمين',
      'licensing': 'الترخيص',
      'access': 'التحكم في الوصول',
      'security': 'الأمان',
      'email': 'تقارير البريد الإلكتروني',
      'add': 'إضافة',
      'edit': 'تعديل',
      'delete': 'حذف',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'search': 'بحث',
      'filter': 'تصفية',
      'export': 'تصدير',
      'refresh': 'تحديث',
      'active': 'نشط',
      'inactive': 'غير نشط',
      'loading': 'جاري التحميل...',
      'error': 'خطأ',
      'success': 'نجح',
      'login': 'تسجيل الدخول',
      'logout': 'تسجيل الخروج',
      'username': 'اسم المستخدم',
      'password': 'كلمة المرور',
      'welcome': 'مرحباً',
      // Mobile - Common
      'home': 'الرئيسية',
      'workouts': 'التمارين',
      'attendance': 'الحضور',
      'statistics': 'الإحصائيات',
      'profile': 'الملف الشخصي',
      'myTrainees': 'المتدربين',
      'classes': 'الفصول',
      // Mobile - Sessions
      'sessions': 'الجلسات',
      'bookSession': 'حجز جلسة',
      'selectTrainer': 'اختر المدرب',
      'selectDate': 'اختر التاريخ',
      'selectTime': 'اختر الوقت',
      'upcomingSessions': 'الجلسات القادمة',
      'noSessions': 'لا توجد جلسات مجدولة',
      // Mobile - Home Activity
      'homeActivity': 'النشاط المنزلي',
      'addActivity': 'إضافة نشاط',
      'activityType': 'نوع النشاط',
      'activityName': 'اسم النشاط',
      'duration': 'المدة',
      'notes': 'ملاحظات',
      'recentActivities': 'الأنشطة الأخيرة',
      // Mobile - Trainer
      'schedule': 'الجدول',
      'programs': 'البرامج',
      'tips': 'النصائح',
      'reviews': 'التقييمات',
      'createProgram': 'إنشاء برنامج',
      'createTip': 'إنشاء نصيحة',
      'todaySessions': 'جلسات اليوم',
      'upcoming': 'القادمة',
      // Mobile - Developer
      'developer': 'المطور',
      'licenses': 'التراخيص',
      'branches': 'الفروع',
      'backup': 'النسخ الاحتياطي',
      'auditLog': 'سجل التدقيق',
      'support': 'الدعم',
      'generateLicense': 'توليد ترخيص',
      'addBranch': 'إضافة فرع',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
