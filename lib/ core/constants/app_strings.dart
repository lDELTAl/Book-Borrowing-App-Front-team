class AppStrings {
  AppStrings._();

  static String _currentLanguageCode = 'en';

  static const Map<String, String> _arabic = {
    'Welcome': 'مرحباً',
    'Borrow Books Easily': 'استعر الكتب بكل سهولة',
    'Login': 'تسجيل الدخول',
    'Create Account': 'إنشاء حساب',
    'Admin Login': 'تسجيل دخول المدير',
    'User Login': 'تسجيل دخول المستعير',
    'User': 'مستخدم',
    'Admin': 'مدير',
    'Phone Number or Email': 'رقم الهاتف أو البريد الإلكتروني',
    'Phone Number': 'رقم الهاتف',
    'Email': 'البريد الإلكتروني',
    'Email Address': 'عنوان البريد الإلكتروني',
    'Name': 'الاسم',
    'Full Name': 'الاسم الكامل',
    'Password': 'كلمة المرور',
    'Confirm Password': 'تأكيد كلمة المرور',
    'Account type': 'نوع الحساب',
    'Administrator / Owner': 'المدير / المالك',
    'Library Member': 'عضو المكتبة',
    'Phone or email': 'رقم الهاتف أو البريد الإلكتروني',
    'Checking your account...': 'جارٍ التحقق من حسابك...',
    'Checking your saved session...': 'جارٍ التحقق من جلسة الدخول المحفوظة...',
    'Retry': 'إعادة المحاولة',
    'Try again': 'حاول مرة أخرى',
    'Go to login': 'الانتقال إلى تسجيل الدخول',
    'Cancel': 'إلغاء',
    'Close': 'إغلاق',
    'Save': 'حفظ',
    'Update': 'تحديث',
    'Add': 'إضافة',
    'Edit': 'تعديل',
    'Delete': 'حذف',
    'Confirm': 'تأكيد',
    'Continue': 'متابعة',
    'Back': 'رجوع',
    'Search': 'بحث',
    'Home': 'الرئيسية',
    'Explore': 'استكشاف',
    'favorites': 'المفضلة',
    'All': 'الكل',
    'Library': 'المكتبة',
    'Books': 'الكتب',
    'books': 'كتب',
    'Book Details': 'تفاصيل الكتاب',
    'Description': 'الوصف',
    'Category': 'الفئة',
    'Categories': 'الفئات',
    'Author': 'المؤلف',
    'Price': 'السعر',
    'Available Qty': 'الكمية المتاحة',
    'Actions': 'الإجراءات',
    'Add Book': 'إضافة كتاب',
    'Add to Borrow Order': 'إضافة إلى طلب الاستعارة',
    'Borrow request added to My Orders': 'أُضيف طلب الاستعارة إلى طلباتي',
    'Borrowing request': 'طلب استعارة',
    'Choose return date': 'اختر تاريخ الإرجاع',
    'Available': 'متاح',
    'Currently Unavailable': 'غير متاح حالياً',
    'Not available': 'غير متاح',
    'Out of stock': 'نفدت الكمية',
    'No books are available yet.': 'لا توجد كتب متاحة حالياً.',
    'No matching books found': 'لم يتم العثور على كتب مطابقة',
    'Book Title': 'عنوان الكتاب',
    'Books & Stock': 'الكتب والمخزون',
    'Manage the library catalogue and available quantities.':
        'إدارة فهرس المكتبة والكميات المتاحة.',
    'Search by book title or category...': 'ابحث بعنوان الكتاب أو الفئة...',
    'Search books, authors or categories...':
        'ابحث عن الكتب أو المؤلفين أو الفئات...',
    'Edit book': 'تعديل الكتاب',
    'Delete book': 'حذف الكتاب',
    'Add category': 'إضافة فئة',
    'Add Category': 'إضافة فئة',
    'Category name': 'اسم الفئة',
    'For example: Literature': 'مثال: الأدب',
    'Choose a category loaded from the server first.':
        'اختر فئة محمّلة من الخادم أولاً.',
    'No categories yet. Use + to add the first one.':
        'لا توجد فئات بعد. استخدم + لإضافة أول فئة.',
    'Borrow Orders': 'طلبات الاستعارة',
    'View borrowing requests and payment details from the server.':
        'عرض طلبات الاستعارة وتفاصيل الدفع من الخادم.',
    'Borrowing details': 'تفاصيل الاستعارة',
    'Delivery & payment': 'التوصيل والدفع',
    'Mark order as sent?': 'تحديد الطلب على أنه مُرسل؟',
    'The backend will deduct the requested copies from the library stock when this change succeeds.':
        'سيخصم النظام النسخ المطلوبة من مخزون المكتبة عند نجاح هذا التغيير.',
    'Reject payment and cancel this order?': 'رفض الدفع وإلغاء هذا الطلب؟',
    'The order will be cancelled. If its books were already deducted from stock, their quantities will be restored.':
        'سيُلغى الطلب. إذا خُصمت كتبه من المخزون مسبقاً، فستُعاد كمياتها.',
    'Keep order': 'الإبقاء على الطلب',
    'Reject payment': 'رفض الدفع',
    'Refresh': 'تحديث',
    'Manager Reports': 'تقارير المدير',
    'A visual overview of borrowing activity.': 'عرض مرئي لنشاط الاستعارة.',
    'Reporting period': 'الفترة الزمنية للتقرير',
    'Weekly trend': 'الاتجاه الأسبوعي',
    'Waiting for API data': 'بانتظار بيانات الواجهة البرمجية',
    'Weekly breakdown will appear when the report API provides it.':
        'سيظهر التفصيل الأسبوعي عند توفيره من واجهة التقارير.',
    'Library Manager': 'مدير المكتبة',
    'Admin (Owner)': 'المدير (المالك)',
    'ADMIN PANEL': 'لوحة المدير',
    'Admin Profile': 'الملف الشخصي للمدير',
    'Library manager account information.': 'معلومات حساب مدير المكتبة.',
    'Damascus University Library': 'مكتبة جامعة دمشق',
    'Account information': 'معلومات الحساب',
    'Personal information': 'المعلومات الشخصية',
    'Profile': 'الملف الشخصي',
    'Language & direction': 'اللغة واتجاه الواجهة',
    'English / العربية': 'العربية / English',
    'Log out': 'تسجيل الخروج',
    'Favorites': 'المفضلة',
    'No favorite books yet': 'لا توجد كتب في المفضلة بعد',
    'Tap the heart icon on any book to save it here.':
        'اضغط على رمز القلب في أي كتاب لإضافته إلى هنا.',
    'My Orders': 'طلباتي',
    'Borrowing cart': 'سلة الاستعارة',
    'Clear orders': 'مسح الطلبات',
    'Submitted orders': 'الطلبات المرسلة',
    'No orders yet': 'لا توجد طلبات بعد',
    'Books you add for borrowing will appear here.':
        'ستظهر هنا الكتب التي تضيفها للاستعارة.',
    'Details': 'التفاصيل',
    'Confirm receipt': 'تأكيد استلام الطلب',
    'Delivery address': 'عنوان التوصيل',
    'Order summary': 'ملخص الطلب',
    'Estimated total': 'المجموع التقديري',
    'Continue with order': 'متابعة الطلب',
    'Submit order': 'إرسال الطلب',
    'Submitting order...': 'جارٍ إرسال الطلب...',
    'Order submitted': 'تم إرسال الطلب',
    'The borrowing cart is empty.': 'سلة الاستعارة فارغة.',
    'Please choose a return date for every book':
        'يرجى اختيار تاريخ إرجاع لكل كتاب',
    'Remove book': 'إزالة الكتاب',
    'Please enter a valid amount': 'أدخل مبلغاً صحيحاً',
    'Please enter the amount to pay': 'أدخل المبلغ المطلوب دفعه',
    'Please enter the transfer code': 'أدخل رمز التحويل',
    'Payment': 'الدفع',
    'Pay with Sham Cash': 'الدفع عبر شام كاش',
    'Scan the QR code to make your payment': 'امسح رمز QR لإتمام الدفع',
    'Sham Cash QR': 'رمز شام كاش',
    'Expected transfer amount': 'مبلغ التحويل المتوقع',
    'Transfer code': 'رمز التحويل',
    'Enter the transfer code': 'أدخل رمز التحويل',
    'Enter your address': 'أدخل عنوانك',
    'Order submitted. Payment is awaiting administrator verification.':
        'تم إرسال الطلب. الدفع بانتظار تأكيد المدير.',
    'Receipt confirmed.': 'تم تأكيد استلام الطلب.',
    'No more copies are available': 'لا توجد نسخ إضافية متاحة',
    'Delete book?': 'حذف الكتاب؟',
    'Book deleted from the library.': 'تم حذف الكتاب من المكتبة.',
    'UI preview only: the language choices and the rest of the app are not connected to a translation system yet.':
        'معاينة الواجهة فقط: أصبحت خيارات اللغة تطبّق الترجمة على كامل التطبيق.',
    'Display language': 'لغة العرض',
    'Choose a language and preview how the reading app will be laid out.':
        'اختر اللغة واتجاه عرض التطبيق.',
    'Direction preview': 'معاينة الاتجاه',
    'LTR  ↔  RTL': 'يسار إلى يمين ↔ يمين إلى يسار',
    'English': 'الإنجليزية',
    'Left-to-right layout · LTR': 'واجهة من اليسار إلى اليمين · LTR',
    'Current preview': 'اللغة الحالية',
    'Preview option': 'اختيار اللغة',
    'Arabic selected': 'تم اختيار العربية',
    'English selected': 'تم اختيار الإنجليزية',
    'Edit Book': 'تعديل الكتاب',
    'Add New Book': 'إضافة كتاب جديد',
    'Update Book': 'تحديث الكتاب',
    'Save Book': 'حفظ الكتاب',
    'Loading categories...': 'جارٍ تحميل الفئات...',
    'No categories yet': 'لا توجد فئات بعد',
    'Select a category': 'اختر فئة',
    'Cover image URL (optional)': 'رابط صورة الغلاف (اختياري)',
    'Required': 'مطلوب',
    'Enter a valid http or https image URL':
        'أدخل رابط صورة صالحاً يبدأ بـ http أو https',
    'Could not load categories.': 'تعذّر تحميل الفئات.',
    'No books loaded yet.': 'لم يتم تحميل أي كتب بعد.',
    'No books match your search.': 'لا توجد كتب تطابق بحثك.',
    'Book updated in the library.': 'تم تحديث الكتاب في المكتبة.',
    'Book added to the library.': 'تمت إضافة الكتاب إلى المكتبة.',
    'Reject this order?': 'رفض هذا الطلب؟',
    'Mark as returned?': 'تحديد الطلب على أنه مُعاد؟',
    'The order will disappear from the manager list and remain visible to the borrower as rejected.':
        'سيختفي الطلب من قائمة المدير وسيبقى ظاهراً للمستعير على أنه مرفوض.',
    'The order will disappear from both the manager and borrower order lists.':
        'سيختفي الطلب من قائمتي طلبات المدير والمستعير.',
    'Order rejected and removed from the manager list.':
        'تم رفض الطلب وإزالته من قائمة المدير.',
    'Order marked as returned and removed from the lists.':
        'تم تحديد الطلب على أنه مُعاد وإزالته من القوائم.',
    'Order status updated.': 'تم تحديث حالة الطلب.',
    'Payment rejected, order cancelled, and deducted stock restored.':
        'تم رفض الدفع وإلغاء الطلب وإعادة الكمية المخصومة إلى المخزون.',
    'Payment status updated.': 'تم تحديث حالة الدفع.',
    'Order Status': 'حالة الطلب',
    'Pending approval': 'بانتظار الموافقة',
    'Order ID': 'رقم الطلب',
    'Borrower': 'المستعير',
    'Books & quantities': 'الكتب والكميات',
    'Return date(s)': 'تاريخ/تواريخ الإرجاع',
    'Order total': 'إجمالي الطلب',
    'Payment method': 'طريقة الدفع',
    'Cash': 'نقداً',
    'Sham Cash': 'شام كاش',
    'No borrowing requests have been found.':
        'لم يتم العثور على طلبات استعارة.',
    'No requests match the selected filters.':
        'لا توجد طلبات تطابق عوامل التصفية المحددة.',
    'Reader': 'مستعير',
    'Last 7 days': 'آخر 7 أيام',
    'Previous month': 'الشهر السابق',
    'Custom dates': 'تواريخ مخصصة',
    'Loading report data…': 'جارٍ تحميل بيانات التقرير…',
    'No report data is available for this period.':
        'لا تتوفر بيانات تقرير لهذه الفترة.',
    'Books borrowed': 'الكتب المستعارة',
    'Number of books checked out in this period.':
        'عدد الكتب المستعارة خلال هذه الفترة.',
    'Borrow orders': 'طلبات الاستعارة',
    'Number of borrowing requests in this period.':
        'عدد طلبات الاستعارة خلال هذه الفترة.',
    'No borrowing activity was recorded in this period.':
        'لم يُسجل أي نشاط استعارة خلال هذه الفترة.',
    'Reports': 'التقارير',
    'orders': 'طلبات',
    'Jan': 'ينا',
    'Feb': 'فبر',
    'Mar': 'مار',
    'Apr': 'أبر',
    'May': 'ماي',
    'Jun': 'يون',
    'Jul': 'يول',
    'Aug': 'أغس',
    'Sep': 'سبت',
    'Oct': 'أكت',
    'Nov': 'نوف',
    'Dec': 'ديس',
    'Could not load the catalog.': 'تعذّر تحميل فهرس الكتب.',
    'Search failed. Please try again.': 'فشل البحث. حاول مرة أخرى.',
    'This field is required.': 'هذا الحقل مطلوب.',
    'Please enter a valid phone number.': 'أدخل رقم هاتف صحيحاً.',
    'Please enter a valid email address.': 'أدخل بريداً إلكترونياً صحيحاً.',
    'Password must be at least 8 characters.':
        'يجب ألا تقل كلمة المرور عن 8 أحرف.',
    'Passwords do not match.': 'كلمتا المرور غير متطابقتين.',
    'Please enter your name.': 'أدخل اسمك.',
    'Please enter your phone number or email.':
        'أدخل رقم هاتفك أو بريدك الإلكتروني.',
    'Please enter your password.': 'أدخل كلمة المرور.',
    'Incorrect phone number/email or password.':
        'رقم الهاتف أو البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    'Invalid credentials.': 'بيانات الدخول غير صحيحة.',
    'The provided credentials are incorrect.':
        'بيانات الدخول التي أدخلتها غير صحيحة.',
    'These credentials do not match our records.':
        'بيانات الدخول غير مطابقة لسجلاتنا.',
    'Unauthenticated.':
        'تعذّر التحقق من بيانات الدخول. تحقق من رقم الهاتف أو البريد الإلكتروني وكلمة المرور.',
    'Invalid password.': 'كلمة المرور غير صحيحة.',
    'Incorrect password.': 'كلمة المرور غير صحيحة.',
    'User not found.':
        'لم يتم العثور على الحساب. تحقق من رقم الهاتف أو البريد الإلكتروني.',
    'Account not found.':
        'لم يتم العثور على الحساب. تحقق من رقم الهاتف أو البريد الإلكتروني.',
    'Too many login attempts. Please try again later.':
        'محاولات تسجيل الدخول كثيرة جداً. حاول مرة أخرى لاحقاً.',
    'The request timed out. Please try again.':
        'انتهت مهلة الاتصال. حاول مرة أخرى.',
    'Authentication token is missing.':
        'رمز المصادقة غير موجود. سجّل الدخول مجدداً.',
    'The server returned invalid JSON:': 'أعاد الخادم بيانات غير صالحة:',
    'The server returned status code': 'أعاد الخادم رمز الحالة',
    'Could not connect to the server:': 'تعذّر الاتصال بالخادم:',
    'The request failed:': 'فشل تنفيذ الطلب:',
    'Unable to connect to the server. Please try again.':
        'تعذّر الاتصال بالخادم. حاول مرة أخرى.',
    'Something went wrong. Please try again.': 'حدث خطأ ما. حاول مرة أخرى.',
    'This account is not a reader account.': 'هذا الحساب ليس حساب مستعير.',
    'This account is not an administrator.': 'هذا الحساب ليس حساب مدير.',
    'Login failed. Please try again.': 'فشل تسجيل الدخول. حاول مرة أخرى.',
    'Please enter your phone number or email':
        'أدخل رقم هاتفك أو بريدك الإلكتروني',
    'Email must end with @gmail.com':
        'يجب أن ينتهي البريد الإلكتروني بـ @gmail.com',
    'Phone number must start with 09 and contain 10 digits':
        'يجب أن يبدأ رقم الهاتف بـ 09 وأن يتكون من 10 أرقام',
    'Please enter your password': 'أدخل كلمة المرور',
    'Please enter a password': 'أدخل كلمة مرور',
    'Password must be at least 8 characters':
        'يجب ألا تقل كلمة المرور عن 8 أحرف',
    'Password must not exceed 72 characters':
        'يجب ألا تتجاوز كلمة المرور 72 حرفاً',
    'Please enter your name': 'أدخل اسمك',
    'Please confirm your password': 'يرجى تأكيد كلمة المرور',
    'Passwords do not match': 'كلمتا المرور غير متطابقتين',
    'The API returned an unexpected account type.':
        'أعادت الواجهة البرمجية نوع حساب غير متوقع.',
    'Account creation failed. Please try again.':
        'فشل إنشاء الحساب. حاول مرة أخرى.',
    'API address is not configured. Please try again later.':
        'عنوان الواجهة البرمجية غير مضبوط. حاول مرة أخرى لاحقاً.',
    'API address is not configured.': 'عنوان الواجهة البرمجية غير مضبوط.',
    'Could not restore your session.': 'تعذّر استعادة جلسة الدخول.',
    'Could not restore your session. Check your connection and retry :)':
        'تعذّرت استعادة جلسة الدخول. تحقق من اتصالك وحاول مرة أخرى.',
    'Preparing': 'قيد التجهيز',
    'Pending': 'قيد الانتظار',
    'Sent': 'تم الإرسال',
    'Delivered': 'تم التوصيل',
    'Received': 'تم الاستلام',
    'Returned': 'تمت الإعادة',
    'Paid': 'مدفوع',
    'Unpaid': 'غير مدفوع',
    'Rejected': 'مرفوض',
    'Cancelled': 'ملغى',
    'Unknown': 'غير معروف',
    'Current language': 'اللغة الحالية',
    'Select language': 'اختر اللغة',
    'Your selection updates the whole app immediately and is saved on this device.':
        'يتغير التطبيق فوراً عند اختيار اللغة، ويُحفظ اختيارك على هذا الجهاز.',
  };

  /// يترجم النص المعروف أو صيغته الديناميكية بحسب اللغة المطلوبة.
  static String? translate(String? source, String languageCode) {
    if (source == null || languageCode != 'ar') return source;
    final exact = _arabic[source];
    if (exact != null) return exact;

    final dynamicTranslation = _translateDynamic(source);
    return dynamicTranslation ?? _translateUnknownError(source) ?? source;
  }

  static void setCurrentLanguage(String languageCode) {
    _currentLanguageCode = languageCode;
  }

  static String translateCurrent(String source) =>
      translate(source, _currentLanguageCode) ?? source;

  /// يضيف رسالة عربية حول الخطأ غير المعروف مع إبقاء نصه للتشخيص.
  static String? _translateUnknownError(String source) {
    final normalized = source.toLowerCase();
    if (normalized == 'the given data was invalid.' ||
        normalized == 'validation failed.') {
      return 'البيانات المدخلة غير صحيحة. تحقق من الحقول وحاول مرة أخرى.';
    }

    final requiredField =
        RegExp(r'^The (.+) field is required\.?$', caseSensitive: false)
            .firstMatch(source);
    if (requiredField != null) {
      return 'الحقل ${requiredField.group(1)} مطلوب.';
    }

    final invalidValue =
        RegExp(r'^The selected (.+) is invalid\.?$', caseSensitive: false)
            .firstMatch(source);
    if (invalidValue != null) {
      return 'القيمة المحددة لـ ${invalidValue.group(1)} غير صالحة.';
    }

    const errorIndicators = [
      'error',
      'failed',
      'failure',
      'unable to',
      'could not',
      'not found',
      'invalid',
      'denied',
      'required',
      'must be',
      'please try',
    ];
    if (errorIndicators.any(normalized.contains)) {
      return 'تعذّر إتمام العملية. تفاصيل الخطأ: $source';
    }
    return null;
  }

  /// يطابق أخطاء المصادقة الشائعة وأكواد HTTP برسائل مفهومة للمستخدم.
  static String translateAuthError(
    String? source, {
    int? statusCode,
  }) {
    final message = source?.trim() ?? '';
    if (_currentLanguageCode != 'ar') {
      return message.isEmpty ? 'Login failed. Please try again.' : message;
    }

    if (message.isNotEmpty) {
      final exactOrDynamic = _translateDynamic(message);
      final exact = _arabic[message];
      if (exact != null) return exact;
      if (exactOrDynamic != null) return exactOrDynamic;

      final normalized = message.toLowerCase();
      if (normalized.contains('invalid credential') ||
          normalized.contains('incorrect password') ||
          normalized.contains('password is incorrect') ||
          normalized.contains('wrong password') ||
          normalized.contains('email or password') ||
          normalized.contains('phone or password')) {
        return 'رقم الهاتف أو البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      }
      if (normalized.contains('user not found') ||
          normalized.contains('account not found') ||
          normalized.contains('no user found')) {
        return 'لم يتم العثور على الحساب. تحقق من رقم الهاتف أو البريد الإلكتروني.';
      }
      if (normalized.contains('too many') ||
          normalized.contains('rate limit')) {
        return 'محاولات تسجيل الدخول كثيرة جداً. حاول مرة أخرى لاحقاً.';
      }
      if (normalized.contains('network') ||
          normalized.contains('connection') ||
          normalized.contains('socket')) {
        return 'تعذّر الاتصال بالخادم. تحقق من اتصال الإنترنت وحاول مرة أخرى.';
      }

      if (statusCode == 401 || statusCode == 403) {
        return 'بيانات الدخول غير صحيحة أو لا تملك صلاحية الدخول.';
      }
      if (statusCode == 422) {
        return 'تعذّر تسجيل الدخول. تحقق من رقم الهاتف أو البريد الإلكتروني وكلمة المرور.';
      }
      return 'تعذّر تسجيل الدخول: $message';
    }

    if (statusCode == 401 || statusCode == 403) {
      return 'بيانات الدخول غير صحيحة أو لا تملك صلاحية الدخول.';
    }
    if (statusCode == 422) {
      return 'تعذّر تسجيل الدخول. تحقق من رقم الهاتف أو البريد الإلكتروني وكلمة المرور.';
    }
    return 'فشل تسجيل الدخول. حاول مرة أخرى.';
  }

  static String? _translateDynamic(String source) {
    const apiNotConfiguredPrefix = 'API address is not configured. Run with ';
    if (source.startsWith(apiNotConfiguredPrefix)) {
      return 'عنوان API غير مضبوط. شغّل التطبيق باستخدام الأمر: '
          '${source.substring(apiNotConfiguredPrefix.length)}';
    }
    if (source ==
        'API_BASE_URL must be a valid http or https URL including /api/.') {
      return 'يجب أن يكون API_BASE_URL رابط http أو https صالحاً ويتضمن /api/.';
    }

    final exactAmount = RegExp(r'^Enter exactly (.+)$').firstMatch(source);
    if (exactAmount != null) {
      return 'أدخل المبلغ المحدد تماماً ${exactAmount.group(1)}';
    }

    final copyCount = RegExp(r'^(\d+) copies$').firstMatch(source);
    if (copyCount != null) return '${copyCount.group(1)} نسخ';

    final estimatedAmount = RegExp(
      r'^Estimated amount: (.+)\. The server calculates the official order total\.$',
    ).firstMatch(source);
    if (estimatedAmount != null) {
      return 'المبلغ التقديري: ${estimatedAmount.group(1)}. يحسب الخادم المجموع الرسمي للطلب.';
    }

    final datePattern = RegExp(
      r'\b(\d{1,2}) (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) (\d{4})\b',
    );
    if (datePattern.hasMatch(source)) {
      return source.replaceAllMapped(
        datePattern,
        (match) =>
            '${match.group(1)} ${_arabic[match.group(2)]} ${match.group(3)}',
      );
    }

    final itemSummary =
        RegExp(r'^(.+) · Qty (\d+)(?: · Return (.+))?$').firstMatch(source);
    if (itemSummary != null) {
      final returnDate = itemSummary.group(3);
      return '${itemSummary.group(1)} · الكمية ${itemSummary.group(2)}'
          '${returnDate == null ? '' : ' · الإرجاع $returnDate'}';
    }

    final categoryAdded =
        RegExp(r'^Category "(.+)" added\.$').firstMatch(source);
    if (categoryAdded != null) {
      return 'تمت إضافة الفئة "${categoryAdded.group(1)}".';
    }

    final deleteBook =
        RegExp(r'^Delete "(.+)" from the library\?$').firstMatch(source);
    if (deleteBook != null) return 'حذف "${deleteBook.group(1)}" من المكتبة؟';

    final orderDetails = RegExp(r'^Order #(\d+) details$').firstMatch(source);
    if (orderDetails != null) {
      return 'تفاصيل الطلب رقم ${orderDetails.group(1)}';
    }

    final orderCount = RegExp(r'^(\d+) (orders?|books?)$').firstMatch(source);
    if (orderCount != null) {
      final count = int.tryParse(orderCount.group(1)!) ?? 0;
      final noun = orderCount.group(2)!.startsWith('order')
          ? (count == 1 ? 'طلب' : 'طلبات')
          : (count == 1 ? 'كتاب' : 'كتب');
      return '${orderCount.group(1)} $noun';
    }

    const deliveryPrefix = 'Delivery: ';
    if (source.startsWith(deliveryPrefix)) {
      return 'التوصيل: ${source.substring(deliveryPrefix.length)}';
    }

    for (final entry in <String, String>{
      'Status: ': 'الحالة: ',
      'Payment: ': 'الدفع: ',
      'Order: ': 'الطلب: ',
      'Search failed: ': 'فشل البحث: ',
      'Could not delete book: ': 'تعذّر حذف الكتاب: ',
      'Could not save book: ': 'تعذّر حفظ الكتاب: ',
      'Could not add category: ': 'تعذّر إضافة الفئة: ',
      'Could not remove favorite: ': 'تعذّر حذف الكتاب من المفضلة: ',
      'Could not update favorite: ': 'تعذّر تحديث المفضلة: ',
    }.entries) {
      if (source.startsWith(entry.key)) {
        return '${entry.value}${translate(source.substring(entry.key.length), 'ar')}';
      }
    }

    final qty = RegExp(r'^Qty (\d+)(.*)$').firstMatch(source);
    if (qty != null) return 'الكمية ${qty.group(1)}${qty.group(2)}';

    return null;
  }
}
