import 'package:flutter_test/flutter_test.dart';

import 'package:delta/shared/models/book.dart';
import 'package:delta/shared/services/inventory_service.dart';

void main() {
  test('registerBooks replaces cached quantities with server quantities', () {
    final inventory = InventoryService.instance;
    const firstVersion = Book(
      id: 987654321,
      title: 'Inventory Sync Test',
      author: 'Test Author',
      category: 'Tests',
      quantity: 2,
      price: 1,
      description: 'Test book',
    );
    const updatedVersion = Book(
      id: 987654321,
      title: 'Inventory Sync Test',
      author: 'Test Author',
      category: 'Tests',
      quantity: 7,
      price: 1,
      description: 'Test book',
    );

    inventory.registerBooks([firstVersion]);
    expect(inventory.availableQuantity(firstVersion), 2);

    inventory.registerBooks([updatedVersion]);
    expect(inventory.availableQuantity(updatedVersion), 7);
  });
}
