import '../../ core/ network/api_client.dart';
import '../../ core/ network/api_endpoints.dart';
import '../models/borrow_order.dart';

class BorrowingService {
  const BorrowingService({required this.apiClient, required this.endpoints});

  final ApiClient apiClient;
  final ApiEndpoints endpoints;

  /// يجلب طلبات المستخدم الحالي ويحوّل سجلات الخادم إلى نماذج طلبات.
  Future<List<BorrowOrder>> fetchMyOrders() async {
    final response = await apiClient.get(
      endpoints.path(ApiEndpoints.orders),
      authenticated: true,
    );
    return _records(response)
        .map((record) => BorrowOrder.fromJson(record))
        .toList();
  }

  Future<List<BorrowOrder>> fetchAdminOrders() async {
    final response = await apiClient.get(
      endpoints.path(ApiEndpoints.adminOrders),
      authenticated: true,
    );
    return _records(response)
        .map((record) => BorrowOrder.fromJson(record))
        .toList();
  }

  Future<BorrowOrder> createOrder(BorrowOrder order) async {
    final response = await apiClient.post(
      endpoints.path(ApiEndpoints.createOrder),
      body: order.toJson(),
      authenticated: true,
    );
    return BorrowOrder.fromJson(_asMap(response));
  }

  Future<BorrowOrder> updateOrderStatus(int orderId, String status) async {
    final response = await apiClient.patch(
      endpoints.path(
        ApiEndpoints.updateOrder,
        parameters: {'id': orderId.toString()},
      ),
      body: {'status': status},
      authenticated: true,
    );
    return BorrowOrder.fromJson(_asMap(response));
  }

  Future<BorrowOrder> updatePaymentStatus(int orderId, String status) async {
    final response = await apiClient.patch(
      endpoints.path(
        ApiEndpoints.updatePaymentStatus,
        parameters: {'id': orderId.toString()},
      ),
      body: {'payment_status': status},
      authenticated: true,
    );
    return BorrowOrder.fromJson(_asMap(response));
  }

  List<Map<String, dynamic>> _records(dynamic response) {
    final data = response is Map ? response['data'] : response;
    if (data is! List) {
      throw const FormatException('Expected a list of orders from the API.');
    }
    return data
        .whereType<Map>()
        .map((record) => Map<String, dynamic>.from(record))
        .toList();
  }

  Map<String, dynamic> _asMap(dynamic response) {
    final data = response is Map && response['data'] is Map
        ? response['data']
        : response;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const FormatException('Expected a JSON order object from the API.');
  }
}
