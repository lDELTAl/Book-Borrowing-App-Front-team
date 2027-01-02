import 'order_item.dart';

class BorrowOrder {
  const BorrowOrder({
    this.id,
    this.userId,
    this.borrowerName,
    this.borrowerPhone,
    required this.items,
    required this.status,
    this.paymentStatus,
    this.paymentMethod,
    this.deliveryLocation,
    this.transactionReference,
    this.totalAmount,
    this.createdAt,
  });

  final int? id;
  final int? userId;
  final String? borrowerName;
  final String? borrowerPhone;
  final List<OrderItem> items;
  final String status;
  final String? paymentStatus;
  final String? paymentMethod;
  final String? deliveryLocation;
  final String? transactionReference;
  final double? totalAmount;
  final DateTime? createdAt;

  /// يحوّل بيانات الطلب القادمة من الخادم إلى نموذج تستخدمه الواجهة.
  factory BorrowOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['order_items'] ?? const [];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((item) => OrderItem.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : const <OrderItem>[];
    final rawUser = json['user'];
    final user = rawUser is Map ? Map<String, dynamic>.from(rawUser) : null;

    return BorrowOrder(
      id: _asInt(json['id']),
      userId: _asInt(json['user_id'] ?? json['userId'] ?? user?['id']),
      borrowerName: (user?['name'] ?? json['borrower_name'])?.toString(),
      borrowerPhone: (user?['phone'] ?? json['borrower_phone'])?.toString(),
      items: items,
      status: (json['status'] ?? 'preparing').toString(),
      paymentStatus:
          (json['payment_status'] ?? json['paymentStatus'])?.toString(),
      paymentMethod:
          (json['payment_method'] ?? json['paymentMethod'])?.toString(),
      deliveryLocation:
          (json['delivery_location'] ?? json['address'])?.toString(),
      transactionReference: (json['transaction_reference'] ??
              json['transfer_code'] ??
              json['transactionReference'])
          ?.toString(),
      totalAmount: _asDouble(json['total_amount'] ?? json['total']),
      createdAt: _asDate(json['created_at'] ?? json['createdAt']),
    );
  }

  /// يبني الحقول التي تقبلها Laravel عند إنشاء طلب استعارة جديد.
  Map<String, dynamic> toCreateRequest({
    required String deliveryLocation,
    required String paymentMethod,
    String? transactionReference,
  }) =>
      {
        'items': items.map((item) => item.toRequestJson()).toList(),
        'delivery_location': deliveryLocation,
        'payment_method': paymentMethod,
        if (transactionReference != null && transactionReference.isNotEmpty)
          'transaction_reference': transactionReference,
      };

  /// يبني شكلاً مناسباً للعرض المحلي بعد نجاح إرسال الطلب.
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (userId != null) 'user_id': userId,
        if (borrowerName != null) 'borrower_name': borrowerName,
        if (borrowerPhone != null) 'borrower_phone': borrowerPhone,
        'items': items.map((item) => item.toJson()).toList(),
        'status': status,
        if (paymentStatus != null) 'payment_status': paymentStatus,
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (deliveryLocation != null) 'delivery_location': deliveryLocation,
        if (transactionReference != null)
          'transaction_reference': transactionReference,
        if (totalAmount != null) 'total_amount': totalAmount,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      };

  BorrowOrder copyWith({String? status, String? paymentStatus}) => BorrowOrder(
        id: id,
        userId: userId,
        borrowerName: borrowerName,
        borrowerPhone: borrowerPhone,
        items: items,
        status: status ?? this.status,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        paymentMethod: paymentMethod,
        deliveryLocation: deliveryLocation,
        transactionReference: transactionReference,
        totalAmount: totalAmount,
        createdAt: createdAt,
      );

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
