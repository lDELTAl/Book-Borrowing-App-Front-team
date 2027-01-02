import 'package:flutter/material.dart';
import '../../shared/models/book.dart';
import '../../ features/authentication/login&register/screens/admin_login_page.dart';
import '../../ features/authentication/login&register/screens/login_page.dart';
import '../../ features/authentication/login&register/screens/loading_page.dart';
import '../../ features/authentication/login&register/screens/register_page.dart';
import '../../ features/authentication/login&register/screens/user_login_page.dart';
import '../../ features/user/screens/book_details_page.dart';
import '../../ features/user/screens/favorites_page.dart';
import '../../ features/user/screens/my_orders_page.dart';
import '../../ features/user/screens/payment_page.dart';
import '../../ features/user/screens/profile_page.dart';
import '../../ features/user/screens/user_home_page.dart';
import '../../ features/admin/screens/admin_home_page.dart';
import '../../ features/admin/screens/admin_orders_page.dart';
import '../../ features/admin/screens/admin_profile_page.dart';
import '../../ features/admin/screens/admin_reports_page.dart';
import '../../shared/screens/language_settings_page.dart';

class AppRouter {
  AppRouter._();

  static const login = '/login';
  static const loading = '/loading';
  static const register = '/register';
  static const userLogin = '/user-login';
  static const adminLogin = '/admin-login';
  static const userHome = '/user-home';
  static const bookDetails = '/book-details';
  static const favorites = '/favorites';
  static const myOrders = '/my-orders';
  static const payment = '/payment';
  static const profile = '/profile';
  static const adminHome = '/admin-home';
  static const adminOrders = '/admin-orders';
  static const adminProfile = '/admin-profile';
  static const adminReports = '/admin-reports';
  static const languageSettings = '/language-settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _page(const LoginPage());
      case loading:
        return _page(LoadingPage(isAdmin: settings.arguments == true));
      case register:
        return _page(const RegisterPage());
      case userLogin:
        return _page(const UserLoginPage());
      case adminLogin:
        return _page(const AdminLoginPage());
      case userHome:
        return _page(const UserHomePage());
      case bookDetails:
        final book = settings.arguments;
        if (book is Book) {
          return _page(BookDetailsPage(book: book));
        }
        return _page(const UserHomePage());
      case favorites:
        return _page(const FavoritesPage());
      case myOrders:
        return _page(const MyOrdersPage());
      case payment:
        final arguments = settings.arguments;
        final data = arguments is Map ? arguments : <String, dynamic>{};
        return _page(
          PaymentPage(
            totalAmount: data['total'] is double ? data['total'] as double : 0,
            address: data['address'] as String? ?? '',
          ),
        );
      case profile:
        return _page(const ProfilePage());
      case languageSettings:
        return _page(const LanguageSettingsPage());
      case adminHome:
        return _page(const AdminHomePage());
      case adminOrders:
        return _page(const AdminOrdersPage());
      case adminReports:
        return _page(const AdminReportsPage());
      case adminProfile:
        return _page(const AdminProfilePage());
      default:
        return _page(const LoginPage());
    }
  }

  static PageRoute<T> _page<T>(Widget page) {
    return MaterialPageRoute<T>(builder: (_) => page);
  }

  static Future<T?> push<T>(BuildContext context, String route,
      {Object? arguments}) {
    return Navigator.pushNamed<T>(context, route, arguments: arguments);
  }

  static Future<T?> replace<T>(BuildContext context, String route,
      {Object? arguments}) {
    return Navigator.pushReplacementNamed<T, T>(
      context,
      route,
      arguments: arguments,
    );
  }

  static Future<T?> replaceAndClear<T>(BuildContext context, String route,
      {Object? arguments}) {
    return Navigator.pushNamedAndRemoveUntil<T>(
      context,
      route,
      (route) => false,
      arguments: arguments,
    );
  }

  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.pop<T>(context, result);
  }
}
