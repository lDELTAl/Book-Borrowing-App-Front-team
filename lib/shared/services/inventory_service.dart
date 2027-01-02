import 'package:flutter/foundation.dart';
import '../models/book.dart';

/// يدير نسخة محلية من المخزون لمتابعة الكميات المحجوزة داخل التطبيق.
class InventoryService {
  InventoryService._();

  static final InventoryService instance = InventoryService._();

  final ValueNotifier<int> versionNotifier = ValueNotifier<int>(0);
  final Map<int, int> _totalQuantities = {};
  final Map<int, int> _borrowedQuantities = {};

  /// يسجل إجمالي كميات الكتب قبل حساب المتاح منها للاستعارة.
  void registerBooks(Iterable<Book> books) {
    for (final book in books) {
      _totalQuantities[book.id] = book.quantity;
    }
  }

  int availableQuantity(Book book) {
    final total = _totalQuantities.putIfAbsent(book.id, () => book.quantity);
    return total - (_borrowedQuantities[book.id] ?? 0);
  }

  /// يحجز كل الطلب دفعة واحدة فقط إذا كانت كمية كل الكتب المطلوبة متاحة.
  bool borrowAll(Iterable<Map<String, dynamic>> orders) {
    final requested = <int, int>{};
    final booksById = <int, Book>{};

    for (final order in orders) {
      final book = order['book'] as Book;
      final quantity = order['quantity'] as int;
      requested.update(book.id, (current) => current + quantity,
          ifAbsent: () => quantity);
      booksById[book.id] = book;
    }

    for (final entry in requested.entries) {
      if (availableQuantity(booksById[entry.key]!) < entry.value) return false;
    }

    for (final entry in requested.entries) {
      _borrowedQuantities.update(entry.key, (current) => current + entry.value,
          ifAbsent: () => entry.value);
    }
    versionNotifier.value++;
    return true;
  }
}
