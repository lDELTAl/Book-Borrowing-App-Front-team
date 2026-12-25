import 'order_item.dart';

class BorrowOrder {
  const BorrowOrder({
    this.id,
    this.userId,
    required this.items,
    required this.status,
    this.paymentStatus,
    this.address,
    this.transferCode,
    this.totalAmount,
    this.createdAt,
  });

  final int? id;
  final int? userId;
  final List<OrderItem> items;
  final String status;
  final String? paymentStatus;
  final String? address;
  final String? transferCode;
  final double? totalAmount;
  final DateTime? createdAt;

  factory BorrowOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['order_items'] ?? const [];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((item) => OrderItem.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : const <OrderItem>[];

    return BorrowOrder(
      id: _asInt(json['id']),
      userId: _asInt(json['user_id'] ?? json['userId']),
      items: items,
      status: (json['status'] ?? 'pending').toString(),
      paymentStatus:
          (json['payment_status'] ?? json['paymentStatus'])?.toString(),
      address: json['address']?.toString(),
      transferCode: (json['transfer_code'] ?? json['transferCode'])?.toString(),
      totalAmount: _asDouble(json['total_amount'] ?? json['total']),
      createdAt: _asDate(json['created_at'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (userId != null) 'user_id': userId,
        'items': items.map((item) => item.toJson()).toList(),
        'status': status,
        if (paymentStatus != null) 'payment_status': paymentStatus,
        if (address != null) 'address': address,
        if (transferCode != null) 'transfer_code': transferCode,
        if (totalAmount != null) 'total_amount': totalAmount,
      };

  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  static DateTime? _asDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
