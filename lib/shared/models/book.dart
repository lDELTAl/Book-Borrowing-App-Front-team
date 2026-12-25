import 'dart:ui';

class Book {
  final int id;
  final String title;
  final String author;
  final String category;
  final int? categoryId;
  final int quantity;
  final double price;
  final String description;
  final String? imageUrl;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    this.categoryId,
    required this.quantity,
    required this.price,
    required this.description,
    this.imageUrl,
  });

  Color get shelfColor {
    const palette = [
      Color(0xFF3B1F3F),
      Color(0xFFC96B4B),
      Color(0xFFE2A84B),
      Color(0xFF537A6E),
      Color(0xFF3A5A6B),
      Color(0xFF6B8E7E),
      Color(0xFFB7955B),
      Color(0xFFC47D64),
    ];
    return palette[(id * 5 + 3) % palette.length];
  }

  double get shelfHeight {
    const heights = [134.0, 140.0, 146.0, 152.0, 158.0, 164.0, 170.0, 176.0];
    return heights[(id * 3 + 1) % heights.length];
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    final rawCategory = json['category'] ?? json['category_name'] ?? '';
    final category = rawCategory is Map
        ? (rawCategory['name'] ?? rawCategory['title'] ?? '').toString()
        : rawCategory.toString();
    final rawCategoryId =
        json['category_id'] ?? (rawCategory is Map ? rawCategory['id'] : null);
    return Book(
      id: _asInt(json['id']),
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      category: category,
      categoryId: rawCategoryId == null ? null : _asInt(rawCategoryId),
      quantity: _asInt(
        json['quantity'] ??
            json['available_quantity'] ??
            json['stock_quantity'],
      ),
      price: _asDouble(json['price']),
      description: (json['description'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? json['imageUrl'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id > 0) 'id': id,
        'title': title,
        'author': author,
        if (categoryId != null) 'category_id': categoryId,
        'quantity': quantity,
        'price': price,
        'description': description,
        if (imageUrl != null) 'image_url': imageUrl,
      };

  static int _asInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
