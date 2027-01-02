class OrderItem {
  const OrderItem({
    required this.bookId,
    required this.quantity,
    this.bookTitle,
    this.returnDate,
    this.unitPrice,
    this.subtotal,
  });

  final int bookId;
  final int quantity;
  final String? bookTitle;
  final DateTime? returnDate;
  final double? unitPrice;
  final double? subtotal;

  /// يحوّل بيانات عنصر الطلب من الخادم إلى نموذج موحد للواجهة.
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final rawBook = json['book'];
    final book = rawBook is Map ? Map<String, dynamic>.from(rawBook) : null;

    return OrderItem(
      bookId: _asInt(json['book_id'] ?? json['bookId'] ?? book?['id']),
      quantity: _asInt(json['quantity']),
      bookTitle:
          (json['book_title'] ?? json['title'] ?? book?['title'])?.toString(),
      returnDate: _asDate(json['return_date'] ?? json['returnDate']),
      unitPrice: _asDouble(
          json['unit_price'] ?? json['price_at_order'] ?? json['price']),
      subtotal: _asDouble(json['subtotal']),
    );
  }

  /// يبني الحقول التي تقبلها Laravel لعنصر الطلب عند الإرسال.
  Map<String, dynamic> toRequestJson() => {
        'book_id': bookId,
        'quantity': quantity,
        if (returnDate != null) 'return_date': _formatDate(returnDate!),
      };

  /// يضيف تفاصيل العرض المحلية إلى حقول عنصر الطلب.
  Map<String, dynamic> toJson() => {
        ...toRequestJson(),
        if (bookTitle != null) 'book_title': bookTitle,
        if (unitPrice != null) 'unit_price': unitPrice,
        if (subtotal != null) 'subtotal': subtotal,
      };

  static int _asInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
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

  static String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
