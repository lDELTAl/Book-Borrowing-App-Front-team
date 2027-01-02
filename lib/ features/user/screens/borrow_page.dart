import 'package:flutter/material.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/models/book.dart';

class BookDetailsPage extends StatelessWidget {
  final Book book;

  const BookDetailsPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: const Center(
        child: AppText('Book Details'),
      ),
    );
  }
}
