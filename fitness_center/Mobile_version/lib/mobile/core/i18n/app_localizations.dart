// ═══════════════════════════════════════════════════════════════
// App Localizations - English & Spanish (Mexico)
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLocale { en, es }

class AppLocalizations {
  final AppLocale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(AppLocale.en);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // ─── Login ───────────────────────────────────────────────
  String get appTitle => _t['appTitle']!;
  String get appTagline => _t['appTagline']!;
  String get appVersion => _t['appVersion']!;
  String get signIn => _t['signIn']!;
  String get username => _t['username']!;
  String get password => _t['password']!;
  String get enterUsername => _t['enterUsername']!;
  String get enterPassword => _t['enterPassword']!;
  String get invalidCredentials => _t['invalidCredentials']!;
  String get loginError => _t['loginError']!;
  String get encrypted => _t['encrypted']!;
  String get fuelYourPerformance => _t['fuelYourPerformance']!;
  String get enterCredentialsMsg => _t['enterCredentialsMsg']!;
  String get forgotPassword => _t['forgotPassword']!;

  // ─── Navigation ─────────────────────────────────────────
  String get home => _t['home']!;
  String get workouts => _t['workouts']!;
  String get statistics => _t['statistics']!;
  String get profile => _t['profile']!;
  String get attendance => _t['attendance']!;
  String get shop => _t['shop']!;
  String get nutrition => _t['nutrition']!;
  String get myPlan => _t['myPlan']!;
  String get history => _t['history']!;
  String get classes => _t['classes']!;
  String get programs => _t['programs']!;
  String get sessions => _t['sessions']!;

  // ─── Dashboard ──────────────────────────────────────────
  String get threeToGo => _t['threeToGo']!;
  String get nextTraining => _t['nextTraining']!;
  String get start => _t['start']!;
  String get thisWeek => _t['thisWeek']!;
  String get workout => _t['workout']!;
  String get aerobic => _t['aerobic']!;
  String get min => _t['min']!;
  String get kcal => _t['kcal']!;
  String get welcomeBack => _t['welcomeBack']!;
  String get activeSubscriptions => _t['activeSubscriptions']!;
  String get totalMembers => _t['totalMembers']!;
  String get totalCoaches => _t['totalCoaches']!;
  String get sessionsToday => _t['sessionsToday']!;

  // ─── Marketing Carousel ─────────────────────────────────
  String get carousel1Title => _t['carousel1Title']!;
  String get carousel1Subtitle => _t['carousel1Subtitle']!;
  String get carousel1CTA => _t['carousel1CTA']!;
  String get carousel2Title => _t['carousel2Title']!;
  String get carousel2Subtitle => _t['carousel2Subtitle']!;
  String get carousel2CTA => _t['carousel2CTA']!;
  String get carousel3Title => _t['carousel3Title']!;
  String get carousel3Subtitle => _t['carousel3Subtitle']!;
  String get carousel3CTA => _t['carousel3CTA']!;
  String get carousel4Title => _t['carousel4Title']!;
  String get carousel4Subtitle => _t['carousel4Subtitle']!;
  String get carousel4CTA => _t['carousel4CTA']!;

  // ─── Quick Actions ───────────────────────────────────────
  String get quickActions => _t['quickActions']!;
  String get startWorkout => _t['startWorkout']!;
  String get logMeal => _t['logMeal']!;
  String get bookSession => _t['bookSession']!;
  String get viewShop => _t['viewShop']!;
  String get trackNutrition => _t['trackNutrition']!;
  String get buyProducts => _t['buyProducts']!;
  String get viewStats => _t['viewStats']!;
  String get startTraining => _t['startTraining']!;
  String get trackMeals => _t['trackMeals']!;
  String get viewProgress => _t['viewProgress']!;
  String get durationLabel => _t['durationLabel']!;
  String get sessionsLabel => _t['sessionsLabel']!;
  String get welcomeFitnessJourney => _t['welcomeFitnessJourney']!;
  String get welcomeBackUser => _t['welcomeBackUser']!;
  String get member => _t['member']!;

  // ─── Onboarding ──────────────────────────────────────────
  String get onboarding1Title => _t['onboarding1Title']!;
  String get onboarding1Subtitle => _t['onboarding1Subtitle']!;
  String get onboarding2Title => _t['onboarding2Title']!;
  String get onboarding2Subtitle => _t['onboarding2Subtitle']!;
  String get onboarding3Title => _t['onboarding3Title']!;
  String get onboarding3Subtitle => _t['onboarding3Subtitle']!;
  String get skip => _t['skip']!;
  String get next => _t['next']!;
  String get getStarted => _t['getStarted']!;

  // ─── Workouts ───────────────────────────────────────────
  String get homeTraining => _t['homeTraining']!;
  String get strength => _t['strength']!;
  String get cardiovascular => _t['cardiovascular']!;
  String get fullBodyWorkouts => _t['fullBodyWorkouts']!;
  String get upperBody => _t['upperBody']!;
  String get seeAll => _t['seeAll']!;
  String get noWorkoutsYet => _t['noWorkoutsYet']!;
  String get endWorkout => _t['endWorkout']!;
  String get workoutInProgress => _t['workoutInProgress']!;
  String get sets => _t['sets']!;
  String get reps => _t['reps']!;
  String get weight => _t['weight']!;
  String get restTimer => _t['restTimer']!;
  String get completed => _t['completed']!;

  // ─── Statistics ─────────────────────────────────────────
  String get calories => _t['calories']!;
  String get heartRate => _t['heartRate']!;
  String get steps => _t['steps']!;
  String get distance => _t['distance']!;
  String get time => _t['time']!;
  String get bpm => _t['bpm']!;
  String get km => _t['km']!;
  String get monthly => _t['monthly']!;
  String get weekly => _t['weekly']!;

  // ─── Attendance ─────────────────────────────────────────
  String get scanBarcode => _t['scanBarcode']!;
  String get scanBarcodeDesc => _t['scanBarcodeDesc']!;
  String get checkIn => _t['checkIn']!;
  String get checkOut => _t['checkOut']!;
  String get attendanceHistory => _t['attendanceHistory']!;
  String get locationRequired => _t['locationRequired']!;
  String get locationVerified => _t['locationVerified']!;
  String get locationFailed => _t['locationFailed']!;
  String get checkInSuccess => _t['checkInSuccess']!;
  String get alreadyCheckedIn => _t['alreadyCheckedIn']!;
  String get noBranchesFound => _t['noBranchesFound']!;

  // ─── Nutrition ──────────────────────────────────────────
  String get dailyPlan => _t['dailyPlan']!;
  String get breakfast => _t['breakfast']!;
  String get lunch => _t['lunch']!;
  String get dinner => _t['dinner']!;
  String get snack => _t['snack']!;
  String get protein => _t['protein']!;
  String get carbs => _t['carbs']!;
  String get fats => _t['fats']!;
  String get totalCalories => _t['totalCalories']!;
  String get noNutritionPlan => _t['noNutritionPlan']!;

  // ─── Shop ───────────────────────────────────────────────
  String get browseProducts => _t['browseProducts']!;
  String get supplements => _t['supplements']!;
  String get apparel => _t['apparel']!;
  String get accessories => _t['accessories']!;
  String get addToCart => _t['addToCart']!;
  String get cart => _t['cart']!;
  String get checkout => _t['checkout']!;
  String get orderPlaced => _t['orderPlaced']!;
  String get orderHistory => _t['orderHistory']!;
  String get noProducts => _t['noProducts']!;
  String get price => _t['price']!;
  String get quantity => _t['quantity']!;
  String get total => _t['total']!;
  String get pending => _t['pending']!;
  String get confirmed => _t['confirmed']!;
  String get delivered => _t['delivered']!;
  String get newToShop => _t['newToShop']!;
  String get newToShopMessage => _t['newToShopMessage']!;
  String get continueShopping => _t['continueShopping']!;
  String get continueShoppingMessage => _t['continueShoppingMessage']!;
  String get vipPerks => _t['vipPerks']!;
  String get vipPerksMessage => _t['vipPerksMessage']!;
  String get items => _t['items']!;
  String get sortProducts => _t['sortProducts']!;
  String get sortBy => _t['sortBy']!;
  String get priceLowHigh => _t['priceLowHigh']!;
  String get priceHighLow => _t['priceHighLow']!;
  String get newest => _t['newest']!;
  String get popularity => _t['popularity']!;
  String get addToWishlist => _t['addToWishlist']!;
  String get removeFromWishlist => _t['removeFromWishlist']!;
  String get wishlist => _t['wishlist']!;

  // ─── Health & Fitness ────────────────────────────────────
  String get healthTracking => _t['healthTracking']!;
  String get targetWeight => _t['targetWeight']!;
  String get currentWeight => _t['currentWeight']!;
  String get fitnessGoals => _t['fitnessGoals']!;
  String get goalWeightLoss => _t['goalWeightLoss']!;
  String get goalMuscleGain => _t['goalMuscleGain']!;
  String get goalStrength => _t['goalStrength']!;
  String get goalEndurance => _t['goalEndurance']!;
  String get goalBodyComposition => _t['goalBodyComposition']!;
  String get targetDate => _t['targetDate']!;
  String get fitnessAchieved => _t['fitnessAchieved']!;
  String get fitnessExpired => _t['fitnessExpired']!;

  // ─── Session Timeline ─────────────────────────────────────
  String get sessionTimeline => _t['sessionTimeline']!;
  String get upcomingSessions => _t['upcomingSessions']!;
  String get pastSessions => _t['pastSessions']!;
  String get sessionAttended => _t['sessionAttended']!;
  String get sessionNoShow => _t['sessionNoShow']!;
  String get sessionExcused => _t['sessionExcused']!;
  String get sessionUnexcused => _t['sessionUnexcused']!;
  String get sessionCancelled => _t['sessionCancelled']!;
  String get attendanceRate => _t['attendanceRate']!;
  String get attendanceReason => _t['attendanceReason']!;

  // ─── Subscription ────────────────────────────────────────
  String get subscriptionCurrentPlan => _t['subscriptionCurrentPlan']!;
  String get basicPlan => _t['basicPlan']!;
  String get premiumPlan => _t['premiumPlan']!;
  String get vipPlan => _t['vipPlan']!;
  String get upgradePlan => _t['upgradePlan']!;
  String get expiresOn => _t['expiresOn']!;
  String get renew => _t['renew']!;
  String get remainingDays => _t['remainingDays']!;
  String get monthlyPrice => _t['monthlyPrice']!;
  String get sessionsPerMonth => _t['sessionsPerMonth']!;
  String get expiringSoon => _t['expiringSoon']!;

  // ─── Medical History ────────────────────────────────────
  String get medicalHistory => _t['medicalHistory']!;
  String get emergencyContacts => _t['emergencyContacts']!;
  String get conditions => _t['conditions']!;
  String get medications => _t['medications']!;
  String get emergencyConditions => _t['emergencyConditions']!;
  String get addCondition => _t['addCondition']!;
  String get addContact => _t['addContact']!;
  String get severity => _t['severity']!;
  String get diagnosedDate => _t['diagnosedDate']!;
  String get treatment => _t['treatment']!;

  // ─── Workout Plans (Trainer) ────────────────────────────
  String get createPlan => _t['createPlan']!;
  String get editPlan => _t['editPlan']!;
  String get assignPlan => _t['assignPlan']!;
  String get planName => _t['planName']!;
  String get selectTrainee => _t['selectTrainee']!;
  String get addExercise => _t['addExercise']!;
  String get exerciseName => _t['exerciseName']!;
  String get day => _t['day']!;
  String get savePlan => _t['savePlan']!;
  String get myTrainees => _t['myTrainees']!;
  String get traineeDetails => _t['traineeDetails']!;
  String get lastVisit => _t['lastVisit']!;
  String get currentPlan => _t['currentPlan']!;
  String get progress => _t['progress']!;
  String get measurements => _t['measurements']!;
  String get addMeasurement => _t['addMeasurement']!;
  String get bodyWeight => _t['bodyWeight']!;
  String get bodyFat => _t['bodyFat']!;
  String get muscleMass => _t['muscleMass']!;
  String get notes => _t['notes']!;

  // ─── Messages ───────────────────────────────────────────
  String get messages => _t['messages']!;
  String get sendMessage => _t['sendMessage']!;
  String get typeMessage => _t['typeMessage']!;
  String get noMessages => _t['noMessages']!;

  // ─── Subscription ───────────────────────────────────────
  String get subscription => _t['subscription']!;
  String get plan => _t['plan']!;
  String get expires => _t['expires']!;
  String get active => _t['active']!;
  String get expired => _t['expired']!;

  // ─── Profile ────────────────────────────────────────────
  String get settings => _t['settings']!;
  String get darkMode => _t['darkMode']!;
  String get notifications => _t['notifications']!;
  String get language => _t['language']!;
  String get logout => _t['logout']!;
  String get demoVersion => _t['demoVersion']!;
  String get trainer => _t['trainer']!;
  String get trainee => _t['trainee']!;

  // ─── Dashboard Extra ─────────────────────────────────────
  String get todaysSchedule => _t['todaysSchedule']!;
  String get noSessionsToday => _t['noSessionsToday']!;
  String get bookASession => _t['bookASession']!;
  String get weeklyProgress => _t['weeklyProgress']!;
  String get membersSessions => _t['membersSessions']!;

  // ─── Sessions Booking ────────────────────────────────────
  String get selectTrainer => _t['selectTrainer']!;
  String get selectTime => _t['selectTime']!;
  String get requestTrainer => _t['requestTrainer']!;
  String get bookSessionAction => _t['bookSessionAction']!;
  String get requestSentAwaiting => _t['requestSentAwaiting']!;
  String get sessionBookedSuccess => _t['sessionBookedSuccess']!;
  String get failedToBook => _t['failedToBook']!;
  String get startSelfTraining => _t['startSelfTraining']!;
  String get selfTrainingStarted => _t['selfTrainingStarted']!;
  String get noTrainersAvailable => _t['noTrainersAvailable']!;
  String get noUpcomingSessions => _t['noUpcomingSessions']!;
  String get errorLoadingTrainers => _t['errorLoadingTrainers']!;
  String get requestPTInfo => _t['requestPTInfo']!;
  String get selfTrainingInfo => _t['selfTrainingInfo']!;

  // ─── Subscription Extra ──────────────────────────────────
  String get includedFeatures => _t['includedFeatures']!;
  String get annual => _t['annual']!;

  // ─── Session Timeline Extra ──────────────────────────────
  String get noSessionsRecorded => _t['noSessionsRecorded']!;
  String get scheduled => _t['scheduled']!;
  String get tomorrow => _t['tomorrow']!;

  // ─── Profile Extra ───────────────────────────────────────
  String get yourStats => _t['yourStats']!;
  String get workoutsLabel => _t['workoutsLabel']!;
  String get hours => _t['hours']!;
  String get achievements => _t['achievements']!;
  String get privacySecurity => _t['privacySecurity']!;
  String get helpSupport => _t['helpSupport']!;
  String get about => _t['about']!;

  // ─── Shop Extra ──────────────────────────────────────────
  String get searchProducts => _t['searchProducts']!;
  String get noProductsFound => _t['noProductsFound']!;
  String get tryDifferentSearch => _t['tryDifferentSearch']!;
  String get clearFilters => _t['clearFilters']!;
  String get emptyCart => _t['emptyCart']!;
  String get startAddingItems => _t['startAddingItems']!;
  String get orderTracking => _t['orderTracking']!;
  String get orderPlacedStep => _t['orderPlacedStep']!;
  String get processingStep => _t['processingStep']!;
  String get shippedStep => _t['shippedStep']!;
  String get deliveredStep => _t['deliveredStep']!;

  // ─── Day Names ───────────────────────────────────────────
  String get mon => _t['mon']!;
  String get tue => _t['tue']!;
  String get wed => _t['wed']!;
  String get thu => _t['thu']!;
  String get fri => _t['fri']!;
  String get sat => _t['sat']!;
  String get sun => _t['sun']!;

  // ─── Hints & Actions ─────────────────────────────────────
  String get retryAction => _t['retryAction']!;
  String get noTrainersHint => _t['noTrainersHint']!;
  String get bookFirstSession => _t['bookFirstSession']!;

  // ─── Common ─────────────────────────────────────────────
  String get save => _t['save']!;
  String get cancel => _t['cancel']!;
  String get delete => _t['delete']!;
  String get edit => _t['edit']!;
  String get search => _t['search']!;
  String get filter => _t['filter']!;
  String get loading => _t['loading']!;
  String get error => _t['error']!;
  String get retry => _t['retry']!;
  String get noData => _t['noData']!;
  String get confirm => _t['confirm']!;
  String get yes => _t['yes']!;
  String get no => _t['no']!;
  String get today => _t['today']!;
  String get yesterday => _t['yesterday']!;
  String get thisMonth => _t['thisMonth']!;
  String get selectDate => _t['selectDate']!;

  Map<String, String> get _t => _translations[locale]!;

  static final Map<AppLocale, Map<String, String>> _translations = {
    AppLocale.en: {
      // Login
      'appTitle': 'IRONPULSE',
      'appTagline': 'HIGH-PERFORMANCE ECOSYSTEM',
      'appVersion': 'v1.48',
      'signIn': 'Sign In',
      'username': 'USERNAME',
      'password': 'PASSWORD',
      'enterUsername': 'Enter your username',
      'enterPassword': 'Enter your password',
      'invalidCredentials': 'Invalid username or password',
      'loginError': 'An error occurred',
      'encrypted': 'AES-256 Encrypted',
      'fuelYourPerformance': 'Fuel your performance',
      'enterCredentialsMsg':
          'Enter your credentials to access your training dashboard.',
      'forgotPassword': 'Forgot?',
      // Navigation
      'home': 'Home',
      'workouts': 'Workouts',
      'statistics': 'Stats',
      'profile': 'Profile',
      'attendance': 'Attendance',
      'shop': 'Shop',
      'nutrition': 'Nutrition',
      'myPlan': 'My Plan',
      'history': 'History',
      'classes': 'Classes',
      'programs': 'Programs',
      'sessions': 'Sessions',
      // Dashboard
      'threeToGo': '3 to go!',
      'nextTraining': 'Next training',
      'start': 'Start',
      'thisWeek': 'This week',
      'workout': 'Workout',
      'aerobic': 'Aerobic',
      'min': 'min',
      'kcal': 'Kcal',
      'welcomeBack': 'Welcome back',
      'activeSubscriptions': 'Active subs',
      'totalMembers': 'Members',
      'totalCoaches': 'Coaches',
      'sessionsToday': 'Sessions today',
      // Marketing Carousel
      'carousel1Title': 'Your New Fitness Challenge',
      'carousel1Subtitle':
          'Join professional training programs and achieve your goals',
      'carousel1CTA': 'Start Now',
      'carousel2Title': 'Expert Personal Trainers',
      'carousel2Subtitle': 'Get personal guidance from the best trainers',
      'carousel2CTA': 'Book Session',
      'carousel3Title': 'Fun Group Workouts',
      'carousel3Subtitle':
          'Train with friends and achieve better results together',
      'carousel3CTA': 'Explore',
      'carousel4Title': 'Latest Gym Equipment',
      'carousel4Subtitle':
          'Train with the best world-class equipment at our center',
      'carousel4CTA': 'Try Now',
      // Quick Actions
      'quickActions': 'Quick Actions',
      'startWorkout': 'Start Workout',
      'logMeal': 'Log Meal',
      'bookSession': 'Book Session',
      'viewShop': 'Shop',
      'trackNutrition': 'Track Nutrition',
      'buyProducts': 'Buy Products',
      'viewStats': 'View Stats',
      'startTraining': 'Start training',
      'trackMeals': 'Track meals',
      'viewProgress': 'View progress',
      'durationLabel': 'Duration',
      'sessionsLabel': 'Sessions',
      'welcomeFitnessJourney': 'Welcome to your fitness journey!',
      'welcomeBackUser': 'Welcome back, {name}!',
      'member': 'Member',
      // Onboarding
      'onboarding1Title': 'Transform Your Body',
      'onboarding1Subtitle':
          'Access personalized workout plans crafted by expert trainers.',
      'onboarding2Title': 'Smart Nutrition',
      'onboarding2Subtitle':
          'Track your meals, count macros, and hit your goals daily.',
      'onboarding3Title': 'Earn Achievements',
      'onboarding3Subtitle':
          'Stay consistent, unlock badges, and compete with friends.',
      'skip': 'Skip',
      'next': 'Next',
      'getStarted': 'Get Started',
      // Workouts
      'homeTraining': 'Workouts',
      'strength': 'Strength',
      'cardiovascular': 'Cardiovascular',
      'fullBodyWorkouts': 'Full-body workouts',
      'upperBody': 'Upper body',
      'seeAll': 'See all',
      'noWorkoutsYet': 'No workouts assigned yet',
      'endWorkout': 'End Workout',
      'workoutInProgress': 'Workout in progress...',
      'sets': 'Sets',
      'reps': 'Reps',
      'weight': 'Weight',
      'restTimer': 'Rest timer',
      'completed': 'Completed',
      // Statistics
      'calories': 'Calories',
      'heartRate': 'Heart rate',
      'steps': 'Steps',
      'distance': 'Distance',
      'time': 'Time',
      'bpm': 'bpm',
      'km': 'km',
      'monthly': 'Monthly',
      'weekly': 'Weekly',
      // Attendance
      'scanBarcode': 'Scan Barcode',
      'scanBarcodeDesc': 'Point your camera at the gym barcode to check in',
      'checkIn': 'Check In',
      'checkOut': 'Check Out',
      'attendanceHistory': 'Attendance History',
      'locationRequired': 'Location access required',
      'locationVerified': 'Location verified',
      'locationFailed': 'Could not verify your location',
      'checkInSuccess': 'Check-in successful!',
      'alreadyCheckedIn': 'Already checked in today',
      'noBranchesFound': 'No gym branches found',
      // Nutrition
      'dailyPlan': 'Daily Plan',
      'breakfast': 'Breakfast',
      'lunch': 'Lunch',
      'dinner': 'Dinner',
      'snack': 'Snack',
      'protein': 'Protein',
      'carbs': 'Carbs',
      'fats': 'Fats',
      'totalCalories': 'Total Calories',
      'noNutritionPlan': 'No nutrition plan assigned',
      // Shop
      'browseProducts': 'Browse Products',
      'supplements': 'Supplements',
      'apparel': 'Apparel',
      'accessories': 'Accessories',
      'addToCart': 'Add to Cart',
      'cart': 'Cart',
      'checkout': 'Checkout',
      'orderPlaced': 'Order placed successfully!',
      'orderHistory': 'Order History',
      'noProducts': 'No products available',
      'price': 'Price',
      'quantity': 'Qty',
      'total': 'Total',
      'pending': 'Pending',
      'confirmed': 'Confirmed',
      'delivered': 'Delivered',
      'newToShop': 'New to shop?',
      'newToShopMessage': 'Check out our beginner-friendly supplements!',
      'continueShopping': 'Continue shopping',
      'continueShoppingMessage': 'Your recent items are waiting!',
      'vipPerks': 'VIP Perks',
      'vipPerksMessage': 'Exclusive discounts and early access!',
      'items': 'items',
      'sortProducts': 'Sort Products',
      'sortBy': 'Sort by',
      'priceLowHigh': 'Price: Low to High',
      'priceHighLow': 'Price: High to Low',
      'newest': 'Newest',
      'popularity': 'Popularity',
      'addToWishlist': 'Add to Wishlist',
      'removeFromWishlist': 'Remove from Wishlist',
      'wishlist': 'Wishlist',
      // Health & Fitness
      'healthTracking': 'Health Tracking',
      'targetWeight': 'Target Weight',
      'currentWeight': 'Current Weight',
      'fitnessGoals': 'Fitness Goals',
      'goalWeightLoss': 'Weight Loss',
      'goalMuscleGain': 'Muscle Gain',
      'goalStrength': 'Strength',
      'goalEndurance': 'Endurance',
      'goalBodyComposition': 'Body Composition',
      'targetDate': 'Target Date',
      'fitnessAchieved': 'Achieved',
      'fitnessExpired': 'Expired',
      // Session Timeline
      'sessionTimeline': 'Session Timeline',
      'upcomingSessions': 'Upcoming Sessions',
      'pastSessions': 'Past Sessions',
      'sessionAttended': 'Attended',
      'sessionNoShow': 'No Show',
      'sessionExcused': 'Excused',
      'sessionUnexcused': 'Unexcused',
      'sessionCancelled': 'Cancelled',
      'attendanceRate': 'Attendance Rate',
      'attendanceReason': 'Reason',
      // Subscription
      'subscriptionCurrentPlan': 'Current Plan',
      'basicPlan': 'Basic',
      'premiumPlan': 'Premium',
      'vipPlan': 'VIP',
      'upgradePlan': 'Upgrade Plan',
      'expiresOn': 'Expires on',
      'renew': 'Renew',
      'remainingDays': 'Remaining days',
      'monthlyPrice': 'Monthly',
      'sessionsPerMonth': 'Sessions/month',
      'expiringSoon': 'Expiring Soon',
      // Medical History
      'medicalHistory': 'Medical History',
      'emergencyContacts': 'Emergency Contacts',
      'conditions': 'Conditions',
      'medications': 'Medications',
      'emergencyConditions': 'Emergency Conditions',
      'addCondition': 'Add Condition',
      'addContact': 'Add Contact',
      'severity': 'Severity',
      'diagnosedDate': 'Diagnosed Date',
      'treatment': 'Treatment',
      // Workout Plans
      'createPlan': 'Create Plan',
      'editPlan': 'Edit Plan',
      'assignPlan': 'Assign Plan',
      'planName': 'Plan name',
      'selectTrainee': 'Select trainee',
      'addExercise': 'Add Exercise',
      'exerciseName': 'Exercise name',
      'day': 'Day',
      'savePlan': 'Save Plan',
      'myTrainees': 'My Trainees',
      'traineeDetails': 'Trainee Details',
      'lastVisit': 'Last visit',
      'currentPlan': 'Current Plan',
      'progress': 'Progress',
      'measurements': 'Measurements',
      'addMeasurement': 'Add Measurement',
      'bodyWeight': 'Body Weight',
      'bodyFat': 'Body Fat',
      'muscleMass': 'Muscle Mass',
      'notes': 'Notes',
      // Messages
      'messages': 'Messages',
      'sendMessage': 'Send',
      'typeMessage': 'Type a message...',
      'noMessages': 'No messages yet',
      // Subscription
      'subscription': 'Subscription',
      'plan': 'Plan',
      'expires': 'Expires',
      'active': 'Active',
      'expired': 'Expired',
      // Common
      'save': 'Save',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'edit': 'Edit',
      'search': 'Search',
      'filter': 'Filter',
      'loading': 'Loading...',
      'error': 'Error',
      'retry': 'Retry',
      'noData': 'No data',
      'confirm': 'Confirm',
      'yes': 'Yes',
      'no': 'No',
      'today': 'Today',
      'yesterday': 'Yesterday',
      'thisMonth': 'This Month',
      'selectDate': 'Select date',
      'trainer': 'Trainer',
      'trainee': 'Trainee',
      'settings': 'Settings',
      'darkMode': 'Dark Mode',
      'language': 'Language',
      'notifications': 'Notifications',
      'logout': 'Sign Out',
      'demoVersion': 'Demo version',
      // Dashboard Extra
      'todaysSchedule': 'Today\'s Schedule',
      'noSessionsToday': 'No sessions today',
      'bookASession': 'Book a session',
      'weeklyProgress': 'Weekly Progress',
      'membersSessions': 'members / sessions',
      // Sessions Booking
      'selectTrainer': 'Select Trainer',
      'selectTime': 'Select Time',
      'requestTrainer': 'Request Trainer',
      'bookSessionAction': 'Book Session',
      'requestSentAwaiting': 'Request sent! Awaiting approval.',
      'sessionBookedSuccess': 'Session booked successfully!',
      'failedToBook': 'Failed to book session: ',
      'startSelfTraining': 'Start Self-Training',
      'selfTrainingStarted': 'Self-training session started!',
      'noTrainersAvailable': 'No trainers available',
      'noUpcomingSessions': 'No upcoming sessions',
      'errorLoadingTrainers': 'Error loading trainers',
      'requestPTInfo': 'Request a trainer for a specific session. Approval required.',
      'selfTrainingInfo': 'Start a self-training session. Track your workout without a trainer.',
      // Subscription Extra
      'includedFeatures': 'Included Features',
      'annual': 'Annual',
      // Session Timeline Extra
      'noSessionsRecorded': 'No sessions recorded',
      'scheduled': 'Scheduled',
      'tomorrow': 'Tomorrow',
      // Profile Extra
      'yourStats': 'Your Stats',
      'workoutsLabel': 'Workouts',
      'hours': 'Hours',
      'achievements': 'Achievements',
      'privacySecurity': 'Privacy & Security',
      'helpSupport': 'Help & Support',
      'about': 'About',
      // Shop Extra
      'searchProducts': 'Search products',
      'noProductsFound': 'No products found',
      'tryDifferentSearch': 'Try a different search',
      'clearFilters': 'Clear filters',
      'emptyCart': 'Your cart is empty',
      'startAddingItems': 'Start adding items to your cart',
      'orderTracking': 'Order Tracking',
      'orderPlacedStep': 'Order Placed',
      'processingStep': 'Processing',
      'shippedStep': 'Shipped',
      'deliveredStep': 'Delivered',
      // Day Names
      'mon': 'Mon',
      'tue': 'Tue',
      'wed': 'Wed',
      'thu': 'Thu',
      'fri': 'Fri',
      'sat': 'Sat',
      'sun': 'Sun',
      // Hints & Actions
      'retryAction': 'Retry',
      'noTrainersHint': 'Try again later or contact support',
      'bookFirstSession': 'Book your first session now',
    },
    AppLocale.es: {
      // Login
      'appTitle': 'IRONPULSE',
      'appTagline': 'ECOSISTEMA DE ALTO RENDIMIENTO',
      'appVersion': 'v1.48',
      'signIn': 'Iniciar Sesión',
      'username': 'USUARIO',
      'password': 'CONTRASEÑA',
      'enterUsername': 'Ingresa tu usuario',
      'enterPassword': 'Ingresa tu contraseña',
      'invalidCredentials': 'Usuario o contraseña incorrectos',
      'loginError': 'Ocurrió un error',
      'encrypted': 'Cifrado AES-256',
      'fuelYourPerformance': 'Potencia tu rendimiento',
      'enterCredentialsMsg':
          'Ingresa tus credenciales para acceder a tu panel de entrenamiento.',
      'forgotPassword': '¿Olvidaste?',
      // Navigation
      'home': 'Inicio',
      'workouts': 'Entrenar',
      'statistics': 'Estadísticas',
      'profile': 'Perfil',
      'attendance': 'Asistencia',
      'shop': 'Tienda',
      'nutrition': 'Nutrición',
      'myPlan': 'Mi Plan',
      'history': 'Historial',
      'classes': 'Clases',
      'programs': 'Programas',
      'sessions': 'Sesiones',
      // Dashboard
      'threeToGo': '¡3 por ir!',
      'nextTraining': 'Próximo entrenamiento',
      'start': 'Iniciar',
      'thisWeek': 'Esta semana',
      'workout': 'Entrenamiento',
      'aerobic': 'Aeróbico',
      'min': 'min',
      'kcal': 'Kcal',
      'welcomeBack': 'Bienvenido',
      'activeSubscriptions': 'Suscripciones activas',
      'totalMembers': 'Alumnos',
      'totalCoaches': 'Entrenadores',
      'sessionsToday': 'Sesiones hoy',
      // Marketing Carousel
      'carousel1Title': 'Tu Nuevo Desafío de Fitness',
      'carousel1Subtitle':
          'Únete a programas de entrenamiento profesional y logra tus objetivos',
      'carousel1CTA': 'Comenzar Ahora',
      'carousel2Title': 'Entrenadores Personales Expertos',
      'carousel2Subtitle':
          'Obtén orientación personal de los mejores entrenadores',
      'carousel2CTA': 'Reservar Sesión',
      'carousel3Title': 'Entrenamientos Grupales Divertidos',
      'carousel3Subtitle':
          'Entrena con amigos y logra mejores resultados juntos',
      'carousel3CTA': 'Explorar',
      'carousel4Title': 'El Último Equipo de Gimnasio',
      'carousel4Subtitle':
          'Entrena con el mejor equipo de clase mundial en nuestro centro',
      'carousel4CTA': 'Probar Ahora',
      // Quick Actions
      'quickActions': 'Acciones Rápidas',
      'startWorkout': 'Iniciar Entrenamiento',
      'logMeal': 'Registrar Comida',
      'bookSession': 'Reservar Sesión',
      'viewShop': 'Tienda',
      'trackNutrition': 'Seguir Nutrición',
      'buyProducts': 'Comprar Productos',
      'viewStats': 'Ver Estadísticas',
      'startTraining': 'Iniciar entrenamiento',
      'trackMeals': 'Registrar comidas',
      'viewProgress': 'Ver progreso',
      'durationLabel': 'Duración',
      'sessionsLabel': 'Sesiones',
      'welcomeFitnessJourney': '¡Bienvenido a tu viaje de fitness!',
      'welcomeBackUser': '¡Bienvenido de nuevo, {name}!',
      'member': 'Miembro',
      // Onboarding
      'onboarding1Title': 'Transforma Tu Cuerpo',
      'onboarding1Subtitle':
          'Accede a planes de entrenamiento personalizados creados por entrenadores expertos.',
      'onboarding2Title': 'Nutrición Inteligente',
      'onboarding2Subtitle':
          'Registra tus comidas, cuenta macros y alcanza tus objetivos diarios.',
      'onboarding3Title': 'Gana Logros',
      'onboarding3Subtitle':
          'Mantente constante, desbloquea insignias y compite con amigos.',
      'skip': 'Saltar',
      'next': 'Siguiente',
      'getStarted': 'Comenzar',
      // Workouts
      'homeTraining': 'Entrenamientos',
      'strength': 'Fuerza',
      'cardiovascular': 'Cardiovascular',
      'fullBodyWorkouts': 'Cuerpo completo',
      'upperBody': 'Tren superior',
      'seeAll': 'Ver todo',
      'noWorkoutsYet': 'Sin entrenamientos asignados',
      'endWorkout': 'Finalizar',
      'workoutInProgress': 'Entrenamiento en curso...',
      'sets': 'Series',
      'reps': 'Reps',
      'weight': 'Peso',
      'restTimer': 'Descanso',
      'completed': 'Completado',
      // Statistics
      'calories': 'Calorías',
      'heartRate': 'Frecuencia cardíaca',
      'steps': 'Pasos',
      'distance': 'Distancia',
      'time': 'Tiempo',
      'bpm': 'lpm',
      'km': 'km',
      'monthly': 'Mensual',
      'weekly': 'Semanal',
      // Attendance
      'scanBarcode': 'Escanear Código',
      'scanBarcodeDesc':
          'Apunta tu cámara al código del gimnasio para registrarte',
      'checkIn': 'Entrada',
      'checkOut': 'Salida',
      'attendanceHistory': 'Historial de Asistencia',
      'locationRequired': 'Se requiere acceso a ubicación',
      'locationVerified': 'Ubicación verificada',
      'locationFailed': 'No se pudo verificar tu ubicación',
      'checkInSuccess': '¡Registro exitoso!',
      'alreadyCheckedIn': 'Ya te registraste hoy',
      'noBranchesFound': 'No se encontraron sucursales',
      // Nutrition
      'dailyPlan': 'Plan del Día',
      'breakfast': 'Desayuno',
      'lunch': 'Almuerzo',
      'dinner': 'Cena',
      'snack': 'Snack',
      'protein': 'Proteína',
      'carbs': 'Carbohidratos',
      'fats': 'Grasas',
      'totalCalories': 'Calorías Totales',
      'noNutritionPlan': 'Sin plan de nutrición asignado',
      // Shop
      'browseProducts': 'Explorar Productos',
      'supplements': 'Suplementos',
      'apparel': 'Ropa',
      'accessories': 'Accesorios',
      'addToCart': 'Agregar al Carrito',
      'cart': 'Carrito',
      'checkout': 'Pagar',
      'orderPlaced': '¡Pedido realizado!',
      'orderHistory': 'Historial de Pedidos',
      'noProducts': 'No hay productos disponibles',
      'price': 'Precio',
      'quantity': 'Cant',
      'total': 'Total',
      'pending': 'Pendiente',
      'confirmed': 'Confirmado',
      'delivered': 'Entregado',
      'newToShop': '¿Nuevo en la tienda?',
      'newToShopMessage': '¡Descubre nuestros suplementos para principiantes!',
      'continueShopping': 'Continuar comprando',
      'continueShoppingMessage': '¡Tus artículos recientes te esperan!',
      'vipPerks': 'Ventajas VIP',
      'vipPerksMessage': '¡Descuentos exclusivos y acceso anticipado!',
      'items': 'artículos',
      'sortProducts': 'Ordenar Productos',
      'sortBy': 'Ordenar por',
      'priceLowHigh': 'Precio: Bajo a Alto',
      'priceHighLow': 'Precio: Alto a Bajo',
      'newest': 'Más nuevos',
      'popularity': 'Popularidad',
      'addToWishlist': 'Agregar a Deseos',
      'removeFromWishlist': 'Eliminar de Deseos',
      'wishlist': 'Lista de Deseos',
      // Health & Fitness
      'healthTracking': 'Seguimiento de Salud',
      'targetWeight': 'Peso Objetivo',
      'currentWeight': 'Peso Actual',
      'fitnessGoals': 'Objetivos de Fitness',
      'goalWeightLoss': 'Pérdida de Peso',
      'goalMuscleGain': 'Ganancia Muscular',
      'goalStrength': 'Fuerza',
      'goalEndurance': 'Resistencia',
      'goalBodyComposition': 'Composición Corporal',
      'targetDate': 'Fecha Objetivo',
      'fitnessAchieved': 'Logrado',
      'fitnessExpired': 'Expirado',
      // Session Timeline
      'sessionTimeline': 'Cronología de Sesiones',
      'upcomingSessions': 'Próximas Sesiones',
      'pastSessions': 'Sesiones Pasadas',
      'sessionAttended': 'Asistió',
      'sessionNoShow': 'No Se Presentó',
      'sessionExcused': 'Excusado',
      'sessionUnexcused': 'No Excusado',
      'sessionCancelled': 'Cancelado',
      'attendanceRate': 'Tasa de Asistencia',
      'attendanceReason': 'Razón',
      // Subscription
      'subscriptionCurrentPlan': 'Plan Actual',
      'basicPlan': 'Básico',
      'premiumPlan': 'Premium',
      'vipPlan': 'VIP',
      'upgradePlan': 'Actualizar Plan',
      'expiresOn': 'Expira el',
      'renew': 'Renovar',
      'remainingDays': 'Días restantes',
      'monthlyPrice': 'Mensual',
      'sessionsPerMonth': 'Sesiones/mes',
      'expiringSoon': 'Por Vencer',
      // Medical History
      'medicalHistory': 'Historial Médico',
      'emergencyContacts': 'Contactos de Emergencia',
      'conditions': 'Condiciones',
      'medications': 'Medicamentos',
      'emergencyConditions': 'Condiciones de Emergencia',
      'addCondition': 'Agregar Condición',
      'addContact': 'Agregar Contacto',
      'severity': 'Gravedad',
      'diagnosedDate': 'Fecha de Diagnóstico',
      'treatment': 'Tratamiento',
      // Workout Plans
      'createPlan': 'Crear Plan',
      'editPlan': 'Editar Plan',
      'assignPlan': 'Asignar Plan',
      'planName': 'Nombre del plan',
      'selectTrainee': 'Seleccionar alumno',
      'addExercise': 'Agregar Ejercicio',
      'exerciseName': 'Nombre del ejercicio',
      'day': 'Día',
      'savePlan': 'Guardar Plan',
      'myTrainees': 'Mis Alumnos',
      'traineeDetails': 'Detalles del Alumno',
      'lastVisit': 'Última visita',
      'currentPlan': 'Plan Actual',
      'progress': 'Progreso',
      'measurements': 'Medidas',
      'addMeasurement': 'Agregar Medida',
      'bodyWeight': 'Peso Corporal',
      'bodyFat': 'Grasa Corporal',
      'muscleMass': 'Masa Muscular',
      'notes': 'Notas',
      // Messages
      'messages': 'Mensajes',
      'sendMessage': 'Enviar',
      'typeMessage': 'Escribe un mensaje...',
      'noMessages': 'Sin mensajes aún',
      // Subscription
      'subscription': 'Suscripción',
      'plan': 'Plan',
      'expires': 'Vence',
      'active': 'Activo',
      'expired': 'Expirado',
      // Common
      'save': 'Guardar',
      'cancel': 'Cancelar',
      'delete': 'Eliminar',
      'edit': 'Editar',
      'search': 'Buscar',
      'filter': 'Filtrar',
      'loading': 'Cargando...',
      'error': 'Error',
      'retry': 'Reintentar',
      'noData': 'Sin datos',
      'confirm': 'Confirmar',
      'yes': 'Sí',
      'no': 'No',
      'today': 'Hoy',
      'yesterday': 'Ayer',
      'thisMonth': 'Este Mes',
      'selectDate': 'Seleccionar fecha',
      'trainer': 'Entrenador',
      'trainee': 'Alumno',
      'settings': 'Configuración',
      'darkMode': 'Modo Oscuro',
      'language': 'Idioma',
      'notifications': 'Notificaciones',
      'logout': 'Cerrar Sesión',
      'demoVersion': 'Versión de demostración',
      // Dashboard Extra
      'todaysSchedule': 'Horario de Hoy',
      'noSessionsToday': 'Sin sesiones hoy',
      'bookASession': 'Reservar una sesión',
      'weeklyProgress': 'Progreso Semanal',
      'membersSessions': 'miembros / sesiones',
      // Sessions Booking
      'selectTrainer': 'Seleccionar Entrenador',
      'selectTime': 'Seleccionar Hora',
      'requestTrainer': 'Solicitar Entrenador',
      'bookSessionAction': 'Reservar Sesión',
      'requestSentAwaiting': '¡Solicitud enviada! Esperando aprobación.',
      'sessionBookedSuccess': '¡Sesión reservada exitosamente!',
      'failedToBook': 'Error al reservar: ',
      'startSelfTraining': 'Iniciar Entrenamiento Solo',
      'selfTrainingStarted': '¡Sesión de entrenamiento solo iniciada!',
      'noTrainersAvailable': 'No hay entrenadores disponibles',
      'noUpcomingSessions': 'No hay sesiones programadas',
      'errorLoadingTrainers': 'Error al cargar entrenadores',
      'requestPTInfo': 'Solicita un entrenador para una sesión específica. Requiere aprobación.',
      'selfTrainingInfo': 'Inicia una sesión de entrenamiento solo. Registra tu entrenamiento sin entrenador.',
      // Subscription Extra
      'includedFeatures': 'Características Incluidas',
      'annual': 'Anual',
      // Session Timeline Extra
      'noSessionsRecorded': 'No hay sesiones registradas',
      'scheduled': 'Programada',
      'tomorrow': 'Mañana',
      // Profile Extra
      'yourStats': 'Tus Estadísticas',
      'workoutsLabel': 'Entrenamientos',
      'hours': 'Horas',
      'achievements': 'Logros',
      'privacySecurity': 'Privacidad y Seguridad',
      'helpSupport': 'Ayuda y Soporte',
      'about': 'Acerca de',
      // Shop Extra
      'searchProducts': 'Buscar productos',
      'noProductsFound': 'No se encontraron productos',
      'tryDifferentSearch': 'Intenta una búsqueda diferente',
      'clearFilters': 'Borrar filtros',
      'emptyCart': 'Tu carrito está vacío',
      'startAddingItems': 'Empieza a agregar artículos a tu carrito',
      'orderTracking': 'Seguimiento de Pedido',
      'orderPlacedStep': 'Pedido Realizado',
      'processingStep': 'Procesando',
      'shippedStep': 'Enviado',
      'deliveredStep': 'Entregado',
      // Day Names
      'mon': 'Lun',
      'tue': 'Mar',
      'wed': 'Mié',
      'thu': 'Jue',
      'fri': 'Vie',
      'sat': 'Sáb',
      'sun': 'Dom',
      // Hints & Actions
      'retryAction': 'Reintentar',
      'noTrainersHint': 'Intenta más tarde o contacta soporte',
      'bookFirstSession': 'Reserva tu primera sesión ahora',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'es';

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(
    locale.languageCode == 'es' ? AppLocale.es : AppLocale.en,
  );

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

class LocaleNotifier extends StateNotifier<AppLocale> {
  LocaleNotifier() : super(AppLocale.en);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('app_locale') ?? 'en';
    state = code == 'es' ? AppLocale.es : AppLocale.en;
  }

  Future<void> setLocale(AppLocale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_locale', locale == AppLocale.es ? 'es' : 'en');
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, AppLocale>((ref) {
  return LocaleNotifier();
});
