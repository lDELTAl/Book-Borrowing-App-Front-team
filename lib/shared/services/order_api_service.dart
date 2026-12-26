import '../../ core/ network/api_client.dart';
import '../../ core/ network/api_configuration.dart';
import '../../ core/ network/api_endpoints.dart';
import '../../ core/storage/token_storage.dart';
import '../models/borrow_order.dart';

class OrderApiService {
  OrderApiService({
    required ApiClient apiClient,
    required ApiEndpoints endpoints,
  })  : _apiClient = apiClient,
        _endpoints = endpoints;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;

  static OrderApiService? fromConfiguration({TokenStorage? tokenStorage}) {
    final baseUri = ApiConfiguration.baseUri;
    if (baseUri == null) return null;

    return OrderApiService(
      apiClient: ApiClient(
        baseUri: baseUri,
        tokenStorage: tokenStorage ?? TokenStorage(),
      ),
      endpoints: ApiConfiguration.endpoints,
    );
  }

  Future<BorrowOrder> createOrder({
    required BorrowOrder order,
    required String deliveryLocation,
    required String paymentMethod,
    String? transactionReference,
  }) async {
    final payload = await _apiClient.post(
      _endpoints.path(ApiEndpoints.createOrder),
      body: order.toCreateRequest(
        deliveryLocation: deliveryLocation,
        paymentMethod: paymentMethod,
        transactionReference: transactionReference,
      ),
      authenticated: true,
    );
    final data = _dataFrom(payload);
    if (data is! Map) {
      throw const ApiException(
          'The server returned an invalid order response.');
    }
    return BorrowOrder.fromJson(Map<String, dynamic>.from(data));
  }

  Future<List<BorrowOrder>> fetchMyOrders() async {
    final payload = await _apiClient.get(
      _endpoints.path(ApiEndpoints.orders),
      authenticated: true,
    );
    final data = _dataFrom(payload);
    if (data is! List) {
      throw const ApiException('The server returned an invalid orders list.');
    }
    return data
        .whereType<Map>()
        .map((order) => BorrowOrder.fromJson(Map<String, dynamic>.from(order)))
        .toList();
  }

  Future<List<BorrowOrder>> fetchAdminOrders() async {
    final path = _endpoints.path(ApiEndpoints.adminOrders);
    final firstPage = await _apiClient.get(
      path,
      query: const {'page': '1', 'limit': '100'},
      authenticated: true,
    );
    final orders = _ordersFrom(firstPage);
    final pages = _pageCountFrom(firstPage);

    for (var page = 2; page <= pages; page++) {
      final payload = await _apiClient.get(
        path,
        query: {'page': '$page', 'limit': '100'},
        authenticated: true,
      );
      orders.addAll(_ordersFrom(payload));
    }
    return orders;
  }

  Future<void> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    final payload = await _apiClient.patch(
      _endpoints.path(
        ApiEndpoints.updateOrder,
        parameters: {'id': '$orderId'},
      ),
      body: {'status': status},
      authenticated: true,
    );
    final data = _dataFrom(payload);
    if (data is! Map || data['status']?.toString() != status) {
      throw const ApiException(
        'The server did not confirm the order status change.',
      );
    }
  }

  Future<void> updatePaymentStatus({
    required int orderId,
    required String paymentStatus,
  }) async {
    final payload = await _apiClient.patch(
      _endpoints.path(
        ApiEndpoints.updatePaymentStatus,
        parameters: {'id': '$orderId'},
      ),
      body: {'payment_status': paymentStatus},
      authenticated: true,
    );
    final data = _dataFrom(payload);
    if (data is! Map || data['payment_status']?.toString() != paymentStatus) {
      throw const ApiException(
        'The server did not confirm the payment status change.',
      );
    }
  }

  List<BorrowOrder> _ordersFrom(dynamic payload) {
    final data = _dataFrom(payload);
    if (data is! List) {
      throw const ApiException('The server returned an invalid orders list.');
    }
    return data
        .whereType<Map>()
        .map((order) => BorrowOrder.fromJson(Map<String, dynamic>.from(order)))
        .toList();
  }

  int _pageCountFrom(dynamic payload) {
    if (payload is! Map) return 1;
    final pagination = payload['pagination'];
    if (pagination is! Map) return 1;
    final pages = int.tryParse(pagination['pages']?.toString() ?? '');
    return pages != null && pages > 0 ? pages : 1;
  }

  dynamic _dataFrom(dynamic payload) {
    if (payload is Map && payload['success'] == false) {
      throw ApiException(
        payload['message']?.toString() ?? 'The request was not successful.',
        details: payload['errors'],
      );
    }
    if (payload is Map && payload.containsKey('data')) return payload['data'];
    throw const ApiException('The server response is missing its data field.');
  }

  void close() => _apiClient.close();
}
