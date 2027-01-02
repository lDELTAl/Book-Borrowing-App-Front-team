class AdminReportSummary {
  const AdminReportSummary({
    required this.borrowedBooksCount,
    required this.ordersCount,
  });

  final int borrowedBooksCount;
  final int ordersCount;

  factory AdminReportSummary.fromJson(Map<String, dynamic> json) {
    return AdminReportSummary(
      borrowedBooksCount: _countFrom(json, 'borrowed_books_count'),
      ordersCount: _countFrom(json, 'orders_count'),
    );
  }

  static int _countFrom(Map<String, dynamic> json, String key) {
    final value = json[key];
    final count = value is int ? value : int.tryParse(value?.toString() ?? '');
    if (count == null || count < 0) {
      throw FormatException('The report response has an invalid "$key".');
    }
    return count;
  }
}
