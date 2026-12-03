import 'dart:ui';

class Book {
  final int id;
  final String title;
  final String author;
  final String category;
  final int quantity;
  final double price;
  final String description;
  final String? imageUrl;
  final Color? color;
  final double height;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.quantity,
    required this.price,
    required this.description,
    this.imageUrl,
    this.color,
    this.height = 148,
  });
}