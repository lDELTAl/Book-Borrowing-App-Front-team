import 'package:delta/ core/ network/api_endpoints.dart';
import 'package:delta/shared/models/book.dart';
import 'package:delta/shared/models/borrow_order.dart';
import 'package:delta/shared/models/category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('API models', () {
    test('Book reads Laravel-style scalar values and category resources', () {
      final book = Book.fromJson({
        'id': '12',
        'title': 'Clean Code',
        'author': 'Robert C. Martin',
        'category': {'id': 2, 'name': 'Science'},
        'available_quantity': '4',
        'price': '25.50',
        'description': 'A software craftsmanship handbook.',
      });

      expect(book.id, 12);
      expect(book.category, 'Science');
      expect(book.quantity, 4);
      expect(book.price, 25.5);
    });

    test('Book preserves image and generates a stable shelf appearance', () {
      const original = Book(
        id: 4,
        title: 'Test book',
        author: 'Test author',
        category: 'Science',
        quantity: 2,
        price: 10,
        description: 'Test description',
        imageUrl: 'https://example.com/cover.jpg',
      );

      final restored = Book.fromJson(original.toJson());

      expect(restored.imageUrl, original.imageUrl);
      expect(restored.shelfColor, original.shelfColor);
      expect(restored.shelfHeight, original.shelfHeight);
      expect(original.toJson().containsKey('color'), isFalse);
      expect(original.toJson().containsKey('height'), isFalse);
    });

    test('BorrowOrder reads nested items and preserves return dates', () {
      final order = BorrowOrder.fromJson({
        'id': 7,
        'status': 'preparing',
        'payment_status': 'unpaid',
        'items': [
          {
            'book_id': 12,
            'quantity': 2,
            'return_date': '2027-01-15',
          },
        ],
      });

      expect(order.id, 7);
      expect(order.paymentStatus, 'unpaid');
      expect(order.items, hasLength(1));
      expect(order.items.single.bookId, 12);
      expect(order.items.single.quantity, 2);
      expect(order.items.single.returnDate, DateTime(2027, 1, 15));
    });

    test('Category accepts an id represented as a string', () {
      final category = Category.fromJson({'id': '3', 'name': 'History'});
      expect(category.id, 3);
      expect(category.name, 'History');
    });

    test('API routes resolve configured path parameters', () {
      const endpoints = ApiEndpoints({'updateOrder': 'orders/{id}'});
      expect(
        endpoints.path('updateOrder', parameters: {'id': '42'}),
        'orders/42',
      );
      expect(
        () => endpoints.path('missing'),
        throwsA(isA<StateError>()),
      );
    });
  });
}
