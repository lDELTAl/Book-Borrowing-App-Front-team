class OrderItem {
  const OrderItem({
    required this.bookId,
    required this.quantity,
    this.bookTitle,
    this.returnDate,
    this.unitPrice,
  });

  final int bookId;
  final int quantity;
  final String? bookTitle;
  final DateTime? returnDate;
  final double? unitPrice;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        bookId: _asInt(json['book_id'] ?? json['bookId']),
        quantity: _asInt(json['quantity']),
        bookTitle: (json['book_title'] ?? json['title'])?.toString(),
        returnDate: _asDate(json['return_date'] ?? json['returnDate']),
        unitPrice: _asDouble(json['unit_price'] ?? json['price']),
      );

  Map<String, dynamic> toJson() => {
        'book_id': bookId,
        'quantity': quantity,
        if (returnDate != null)
          'return_date':
              '${returnDate!.year.toString().padLeft(4, '0')}-${returnDate!.month.toString().padLeft(2, '0')}-${returnDate!.day.toString().padLeft(2, '0')}',
        if (unitPrice != null) 'unit_price': unitPrice,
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
}
