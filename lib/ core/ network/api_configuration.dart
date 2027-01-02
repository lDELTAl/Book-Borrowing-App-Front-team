import 'api_endpoints.dart';

/// Runtime API configuration supplied with --dart-define=API_BASE_URL=...
/// The value should include Laravel's /api/ prefix, for example:
/// http://10.0.2.2:8000/api/
class ApiConfiguration {
  ApiConfiguration._();

  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  static const ApiEndpoints endpoints = ApiEndpoints({
    ApiEndpoints.login: 'auth/login',
    ApiEndpoints.adminLogin: 'auth/admin/login',
    ApiEndpoints.register: 'auth/register',
    ApiEndpoints.logout: 'auth/logout',
    ApiEndpoints.currentUser: 'users/me',
    ApiEndpoints.books: 'books',
    ApiEndpoints.bookDetails: 'books/{id}',
    ApiEndpoints.deleteBook: 'admin/books/{id}',
    ApiEndpoints.categories: 'categories',
    ApiEndpoints.createCategory: 'admin/categories',
    ApiEndpoints.favorites: 'favorites',
    ApiEndpoints.favorite: 'favorites/{id}',
    ApiEndpoints.orders: 'orders/my',
    ApiEndpoints.orderDetails: 'orders/{id}',
    ApiEndpoints.borrowerOrderStatus: 'orders/{id}/status',
    ApiEndpoints.createOrder: 'orders',
    ApiEndpoints.adminOrders: 'admin/orders',
    ApiEndpoints.updateOrder: 'admin/orders/{id}/status',
    ApiEndpoints.updatePaymentStatus: 'admin/orders/{id}/payment-status',
    ApiEndpoints.createBook: 'admin/books',
    ApiEndpoints.updateBook: 'admin/books/{id}',
    ApiEndpoints.adminReportSummary: 'admin/reports/summary',
  });

  static Uri? get baseUri {
    final configured = baseUrl.trim();
    if (configured.isEmpty) return null;

    final uri = Uri.tryParse(configured);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        !uri.pathSegments.contains('api')) {
      return null;
    }
    return uri;
  }

  static String get configurationError {
    if (baseUrl.trim().isEmpty) {
      return 'API address is not configured. Run with '
          '--dart-define=API_BASE_URL=http://<host>:<port>/api/.';
    }
    return 'API_BASE_URL must be a valid http or https URL including /api/.';
  }
}
