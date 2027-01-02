/// Route-name constants and a runtime route table supplied by the Laravel
/// contract. Values are intentionally not hard-coded before that contract exists.
class ApiEndpoints {
  const ApiEndpoints(this.routes);

  static const login = 'login';
  static const adminLogin = 'adminLogin';
  static const register = 'register';
  static const logout = 'logout';
  static const currentUser = 'currentUser';
  static const books = 'books';
  static const bookDetails = 'bookDetails';
  static const deleteBook = 'deleteBook';
  static const categories = 'categories';
  static const createCategory = 'createCategory';
  static const favorites = 'favorites';
  static const favorite = 'favorite';
  static const orders = 'orders';
  static const orderDetails = 'orderDetails';
  static const borrowerOrderStatus = 'borrowerOrderStatus';
  static const createOrder = 'createOrder';
  static const adminOrders = 'adminOrders';
  static const updateOrder = 'updateOrder';
  static const updatePaymentStatus = 'updatePaymentStatus';
  static const createBook = 'createBook';
  static const updateBook = 'updateBook';
  static const adminReportSummary = 'adminReportSummary';

  final Map<String, String> routes;

  String path(String name, {Map<String, String> parameters = const {}}) {
    var result = routes[name];
    if (result == null || result.trim().isEmpty) {
      throw StateError('API route "$name" has not been configured.');
    }
    for (final entry in parameters.entries) {
      result = result!.replaceAll('{${entry.key}}', entry.value);
    }
    if (RegExp(r'\{[^}]+\}').hasMatch(result!)) {
      throw StateError('API route "$name" has unresolved parameters: $result');
    }
    return result;
  }
}
