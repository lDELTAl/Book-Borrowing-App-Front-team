import 'package:flutter/foundation.dart';

enum OrderFeedState { idle, loading, loaded, error }

/// Holds the admin order feed until a remote repository is connected.
class AdminOrderStore {
  AdminOrderStore._();

  static final AdminOrderStore instance = AdminOrderStore._();

  final ValueNotifier<List<Map<String, String>>> ordersNotifier =
      ValueNotifier<List<Map<String, String>>>([]);
  final ValueNotifier<OrderFeedState> stateNotifier =
      ValueNotifier<OrderFeedState>(OrderFeedState.idle);
  final ValueNotifier<String?> errorNotifier = ValueNotifier<String?>(null);

  List<Map<String, String>> get orders => ordersNotifier.value;

  void setLoading() {
    errorNotifier.value = null;
    stateNotifier.value = OrderFeedState.loading;
  }

  void setError(String message) {
    errorNotifier.value = message;
    stateNotifier.value = OrderFeedState.error;
  }

  void replaceOrders(Iterable<Map<String, String>> orders) {
    ordersNotifier.value = List<Map<String, String>>.unmodifiable(orders);
    stateNotifier.value = OrderFeedState.loaded;
  }
}
