import 'package:flutter/material.dart';
import '../../../ core/constants/app_colors.dart';
//import '../../../core/constants/app_colors.dart';
import '../../../shared/models/book.dart';
import 'book_details_page.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  final categories = ['All', 'Novels', 'Science', 'History'];
  String selected = 'All';

  // بيانات مؤقتة
  final books = List.generate(
    16,
        (i) => Book(
      id: i,
      title: 'Book ${i + 1}',
      author: 'Author ${i + 1}',
      category: ['Novels', 'Science', 'History'][i % 3],
      quantity: 3,
      price: 10,
      description: 'Description ${i + 1}',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final filtered = selected == 'All'
        ? books
        : books.where((b) => b.category == selected).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: const [
            Icon(
              Icons.menu_book_rounded,
              color: AppColors.primary,
              size: 28,
            ),
            SizedBox(width: 10),
            Text(
              'Library',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.account_circle_outlined,
              color: AppColors.primary,
              size: 28,
            ),
            onPressed: () {
              // افتح صفحة الملف الشخصي هنا
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: categories.map((c) {
                return Padding(
                  padding: const EdgeInsets.all(4),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: selected == c,
                    onSelected: (_) => setState(() => selected = c),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: (filtered.length / 6).ceil(),
              itemBuilder: (context, index) {
                return buildShelf(filtered.skip(index * 6).take(6).toList());
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildShelf(List<Book> shelfBooks) {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: shelfBooks.map(buildBook).toList(),
          ),
        ),
        Container(height: 10, color: Colors.brown.shade300),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget buildBook(Book book) {
    const colors = [AppColors.primary, AppColors.secondary, AppColors.accent];

    return GestureDetector(
      // onTap: () => Navigator.push(
      //   context,
      //   MaterialPageRoute(builder: (_) => book_details_page(book: book)),
      // ),
      child: Container(
        width: 48,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.all(8),
        color: colors[book.id % colors.length],
        child: RotatedBox(
          quarterTurns: 1,
          child: Center(
            child: Text(
              book.title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}