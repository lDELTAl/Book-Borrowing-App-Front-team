import 'package:flutter/material.dart';

import '../../ core/constants/app_strings.dart';
import '../../ core/storage/token_storage.dart';

class AppLocaleController extends ChangeNotifier {
  AppLocaleController({TokenStorage? tokenStorage})
      : _tokenStorage = tokenStorage ?? TokenStorage();

  final TokenStorage _tokenStorage;
  String _languageCode = 'en';

  Locale get locale => Locale(_languageCode);
  String get languageCode => _languageCode;

  /// يستعيد اللغة المحفوظة، ويعتمد الإنجليزية عند تعذر القراءة أو عدم صلاحيتها.
  Future<void> load() async {
    try {
      final storedCode = await _tokenStorage.readLocale();
      if (storedCode == 'ar' || storedCode == 'en') {
        _languageCode = storedCode!;
      }
    } catch (_) {
      _languageCode = 'en';
    }
    AppStrings.setCurrentLanguage(_languageCode);
  }

  /// يحدّث لغة الواجهة فوراً ثم يحفظ اختيار المستخدم على الجهاز.
  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'ar' && languageCode != 'en') return;
    if (_languageCode == languageCode) return;

    _languageCode = languageCode;
    AppStrings.setCurrentLanguage(languageCode);
    notifyListeners();
    try {
      await _tokenStorage.saveLocale(languageCode);
    } catch (_) {
      // يبقى التغيير مطبقاً في الجلسة الحالية حتى لو تعذر حفظه محلياً.
    }
  }
}

class AppLocaleScope extends InheritedNotifier<AppLocaleController> {
  const AppLocaleScope({
    super.key,
    required AppLocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppLocaleController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLocaleScope>();
    assert(scope != null, 'AppLocaleScope is missing above this context.');
    return scope!.notifier!;
  }
}
