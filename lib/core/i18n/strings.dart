import 'package:flutter/material.dart';

/// Manual i18n map (AR/EN). Avoids easy_localization complexity for the MVP.
/// Strings are keyed and looked up via [L10n.of].
class AppLocale {
  const AppLocale(this.code);
  final String code;
  static const AppLocale ar = AppLocale('ar');
  static const AppLocale en = AppLocale('en');
  bool get isRtl => code == 'ar';
  Locale get flutterLocale => Locale(code);
}

class _Strings {
  const _Strings(this.map);
  final Map<String, String> map;
  String operator [](String key) => map[key] ?? key;
}

const _Strings _ar = _Strings({
  'app_name': 'محيّار',
  'app_tagline': 'احجز موعدك بكل هدوء',

  // Splash / Onboarding
  'onboarding_skip': 'تخطٍّ',
  'onboarding_start': 'ابدأ الآن',
  'onboarding_next': 'التالي',
  'onboarding_1_title': 'احجز مواعيدك بسهولة',
  'onboarding_1_subtitle': 'اكتشف الصالونات والعيادات ومراكز الخدمة القريبة منك، واحجز في ثوانٍ.',
  'onboarding_2_title': 'تذكّر بلا اتصال',
  'onboarding_2_subtitle': 'بياناتك محفوظة محلياً — تصفّح مواعيدك حتى دون اتصال بالإنترنت.',
  'onboarding_3_title': 'ثقة في كل موعد',
  'onboarding_3_subtitle': 'تقييمات حقيقية وخدمات واضحة وأسعار شفافة. كل ما تحتاجه للراحة.',

  // Auth
  'login_title': 'مرحباً بعودتك',
  'login_subtitle': 'سجّل دخولك للمتابعة',
  'register_title': 'أنشئ حسابك',
  'register_subtitle': 'ابدأ رحلتك مع محيّار',
  'name': 'الاسم',
  'name_hint': 'اسمك الكامل',
  'email': 'البريد الإلكتروني',
  'email_hint': 'you@example.com',
  'password': 'كلمة المرور',
  'password_hint': '••••••••',
  'sign_in': 'تسجيل الدخول',
  'sign_up': 'إنشاء حساب',
  'or_continue_with': 'أو تابع عبر',
  'google': 'جوجل',
  'no_account': 'ليس لديك حساب؟',
  'have_account': 'لديك حساب؟',
  'err_required': 'هذا الحقل مطلوب',
  'err_email': 'بريد إلكتروني غير صالح',
  'err_password': '٨ أحرف على الأقل',
  'err_name': 'أدخل اسماً صالحاً',

  // Home
  'home': 'الرئيسية',
  'home_greeting': 'مرحباً،',
  'home_guest': 'ضيف',
  'search_hint': 'ابحث عن خدمة أو صالون...',
  'categories': 'الفئات',
  'featured': 'مميّزون',
  'all_providers': 'كل المزوّدين',
  'category_all': 'الكل',
  'category_salon': 'صالونات',
  'category_dental': 'عيادات أسنان',
  'category_general': 'عيادات عامة',
  'category_spa': 'سبا ومراكز',
  'category_craftsman': 'حرفيون',
  'no_results': 'لا توجد نتائج',
  'no_results_sub': 'جرّب تعديل البحث أو الفئة',

  // Provider
  'services': 'الخدمات',
  'gallery': 'معرض الصور',
  'reviews': 'التقييمات',
  'reviews_count': 'تقييم',
  'book_now': 'احجز الآن',
  'distance_km': 'كم',
  'about': 'نبذة',
  'min': 'د',

  // Booking
  'booking_title': 'احجز موعدك',
  'step_service': 'اختر الخدمة',
  'step_date': 'اختر التاريخ',
  'step_time': 'اختر الوقت',
  'step_confirm': 'التأكيد',
  'select_service': 'اختر الخدمة',
  'select_date': 'اختر التاريخ',
  'select_time': 'اختر الوقت المتاح',
  'available_slots': 'الأوقات المتاحة',
  'no_slots': 'لا توجد أوقات متاحة في هذا اليوم',
  'summary': 'ملخّص الحجز',
  'provider': 'المزوّد',
  'service': 'الخدمة',
  'date': 'التاريخ',
  'time': 'الوقت',
  'duration': 'المدة',
  'total': 'الإجمالي',
  'confirm_booking': 'تأكيد الحجز',
  'next': 'التالي',
  'back': 'رجوع',
  'booking_confirmed': 'تم تأكيد حجزك!',
  'booking_confirmed_sub': 'أضفنا الموعد إلى قائمتك',
  'view_bookings': 'عرض مواعيدي',
  'done': 'تم',

  // Bookings
  'my_bookings': 'مواعيدي',
  'upcoming': 'قادمة',
  'past': 'منتهية',
  'no_upcoming': 'لا توجد مواعيد قادمة',
  'no_upcoming_sub': 'احجز موعدك الأول من الصفحة الرئيسية',
  'no_past': 'لا توجد مواعيد منتهية',
  'cancel': 'إلغاء',
  'cancel_confirm': 'هل تريد إلغاء هذا الحجز؟',
  'cancel_yes': 'نعم، ألغِ',
  'cancel_no': 'تراجع',
  'sar': 'ر.س',

  // Booking status
  'status_pending': 'قيد الانتظار',
  'status_confirmed': 'مؤكّد',
  'status_completed': 'مكتمل',
  'status_cancelled': 'ملغى',

  // Favorites
  'favorites': 'المفضلة',
  'no_favorites': 'لا توجد مفضلات',
  'no_favorites_sub': 'أضف مزوّدين إلى المفضلة لمراجعتهم لاحقاً',

  // Profile
  'profile': 'الملف',
  'guest_user': 'مستخدم ضيف',
  'settings': 'الإعدادات',
  'language': 'اللغة',
  'language_ar': 'العربية',
  'language_en': 'English',
  'dark_mode': 'الوضع الليلي',
  'offline_mode': 'وضع عدم الاتصال',
  'offline_mode_sub': 'محاكاة فقدان الشبكة',
  'online': 'متصل',
  'offline': 'غير متصل',
  'about_app': 'عن التطبيق',
  'about_app_sub': 'محيّار — تطبيق حجز المواعيد',
  'logout': 'تسجيل الخروج',
  'logout_confirm': 'هل تريد تسجيل الخروج؟',
  'version': 'الإصدار',

  // Errors / misc
  'error_generic': 'حدث خطأ. حاول مرة أخرى.',
  'retry': 'إعادة المحاولة',
  'loading': 'جارٍ التحميل...',
  'cached': 'من الذاكرة المحلية',
});

const _Strings _en = _Strings({
  'app_name': 'Mihyar',
  'app_tagline': 'Book your appointment calmly',

  'onboarding_skip': 'Skip',
  'onboarding_start': 'Get Started',
  'onboarding_next': 'Next',
  'onboarding_1_title': 'Book appointments with ease',
  'onboarding_1_subtitle': 'Discover salons, clinics and service centers near you and book in seconds.',
  'onboarding_2_title': 'Works offline',
  'onboarding_2_subtitle': 'Your data is stored locally — browse your bookings even without a connection.',
  'onboarding_3_title': 'Trust in every visit',
  'onboarding_3_subtitle': 'Real ratings, clear services and transparent pricing. Everything for peace of mind.',

  'login_title': 'Welcome back',
  'login_subtitle': 'Sign in to continue',
  'register_title': 'Create your account',
  'register_subtitle': 'Start your journey with Mihyar',
  'name': 'Name',
  'name_hint': 'Your full name',
  'email': 'Email',
  'email_hint': 'you@example.com',
  'password': 'Password',
  'password_hint': '••••••••',
  'sign_in': 'Sign in',
  'sign_up': 'Sign up',
  'or_continue_with': 'or continue with',
  'google': 'Google',
  'no_account': "Don't have an account?",
  'have_account': 'Already have an account?',
  'err_required': 'This field is required',
  'err_email': 'Enter a valid email',
  'err_password': 'At least 8 characters',
  'err_name': 'Enter a valid name',

  'home': 'Home',
  'home_greeting': 'Hello,',
  'home_guest': 'Guest',
  'search_hint': 'Search for a service or salon...',
  'categories': 'Categories',
  'featured': 'Featured',
  'all_providers': 'All providers',
  'category_all': 'All',
  'category_salon': 'Salons',
  'category_dental': 'Dental clinics',
  'category_general': 'General clinics',
  'category_spa': 'Spa & wellness',
  'category_craftsman': 'Craftsmen',
  'no_results': 'No results',
  'no_results_sub': 'Try adjusting your search or category',

  'services': 'Services',
  'gallery': 'Gallery',
  'reviews': 'Reviews',
  'reviews_count': 'reviews',
  'book_now': 'Book now',
  'distance_km': 'km',
  'about': 'About',
  'min': 'min',

  'booking_title': 'Book an appointment',
  'step_service': 'Pick a service',
  'step_date': 'Pick a date',
  'step_time': 'Pick a time',
  'step_confirm': 'Confirm',
  'select_service': 'Choose a service',
  'select_date': 'Choose a date',
  'select_time': 'Choose an available time',
  'available_slots': 'Available slots',
  'no_slots': 'No slots available on this day',
  'summary': 'Booking summary',
  'provider': 'Provider',
  'service': 'Service',
  'date': 'Date',
  'time': 'Time',
  'duration': 'Duration',
  'total': 'Total',
  'confirm_booking': 'Confirm booking',
  'next': 'Next',
  'back': 'Back',
  'booking_confirmed': 'Booking confirmed!',
  'booking_confirmed_sub': "We've added it to your list",
  'view_bookings': 'View my bookings',
  'done': 'Done',

  'my_bookings': 'My bookings',
  'upcoming': 'Upcoming',
  'past': 'Past',
  'no_upcoming': 'No upcoming bookings',
  'no_upcoming_sub': 'Book your first appointment from home',
  'no_past': 'No past bookings',
  'cancel': 'Cancel',
  'cancel_confirm': 'Cancel this booking?',
  'cancel_yes': 'Yes, cancel',
  'cancel_no': 'Go back',
  'sar': 'SAR',

  'status_pending': 'Pending',
  'status_confirmed': 'Confirmed',
  'status_completed': 'Completed',
  'status_cancelled': 'Cancelled',

  'favorites': 'Favorites',
  'no_favorites': 'No favorites yet',
  'no_favorites_sub': 'Add providers to favorites to revisit them later',

  'profile': 'Profile',
  'guest_user': 'Guest user',
  'settings': 'Settings',
  'language': 'Language',
  'language_ar': 'العربية',
  'language_en': 'English',
  'dark_mode': 'Dark mode',
  'offline_mode': 'Offline mode',
  'offline_mode_sub': 'Simulate no network',
  'online': 'Online',
  'offline': 'Offline',
  'about_app': 'About app',
  'about_app_sub': 'Mihyar — appointment booking app',
  'logout': 'Log out',
  'logout_confirm': 'Do you want to log out?',
  'version': 'Version',

  'error_generic': 'Something went wrong. Try again.',
  'retry': 'Retry',
  'loading': 'Loading...',
  'cached': 'from local cache',
});

/// Lookup helper bound to a locale.
class L10n {
  const L10n(this.locale);
  final AppLocale locale;
  _Strings get _s => locale.code == 'ar' ? _ar : _en;
  String t(String key) => _s[key];

  static L10n of(BuildContext context) {
    final localizations = Localizations.maybeLocaleOf(context);
    final code = localizations?.languageCode ?? 'ar';
    return L10n(AppLocale(code == 'en' ? 'en' : 'ar'));
  }
}
