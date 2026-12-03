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
  final List<Book> books = [
    const Book(
      id: 1,
      title: '1984',
      author: 'George Orwell',
      category: 'Novels',
      quantity: 3,
      price: 15.0,
      description: 'Dystopian novel about surveillance and control.',
      color: Color(0xFF1F2E3D),
      height: 190,
    ),
    const Book(
      id: 2,
      title: 'Clean Code',
      author: 'Robert C. Martin',
      category: 'Science',
      quantity: 5,
      price: 25.0,
      description: 'A handbook of agile software craftsmanship.',
      color: Color(0xFF537A6E),
      height: 70,
    ),
    const Book(
      id: 3,
      title: 'Sapiens',
      author: 'Yuval Noah Harari',
      category: 'History',
      quantity: 4,
      price: 22.0,
      description: 'A brief history of humankind.',
      color: Color(0xFFC8A96E),
      height: 152,
    ),
    const Book(
      id: 4,
      title: 'The Shadow of the Wind',
      author: 'Carlos Ruiz Zafon',
      category: 'Novels',
      quantity: 2,
      price: 18.0,
      description: 'Mystery and atmosphere set in Barcelona.',
      color: Color(0xFFC47D64),
      height: 140,
    ),
    const Book(
      id: 5,
      title: 'Cosmos',
      author: 'Carl Sagan',
      category: 'Science',
      quantity: 3,
      price: 20.0,
      description: 'Exploration of astronomy and scientific discovery.',
      color: Color(0xFF3A5A6B),
      height: 148,
    ),
    const Book(
      id: 6,
      title: 'The Silk Roads',
      author: 'Peter Frankopan',
      category: 'History',
      quantity: 2,
      price: 24.0,
      description: 'World history viewed through trade routes.',
      color: Color(0xFF6B8E7E),
      height: 142,
    ),
    const Book(
      id: 7,
      title: 'Crime and Punishment',
      author: 'Fyodor Dostoevsky',
      category: 'Novels',
      quantity: 4,
      price: 17.0,
      description: 'Psychological novel exploring guilt and morality.',
      color: Color(0xFF283B4E),
      height: 154,
    ),
    const Book(
      id: 8,
      title: 'Atomic Habits',
      author: 'James Clear',
      category: 'Science',
      quantity: 6,
      price: 19.0,
      description: 'Practical guide to building good habits.',
      color: Color(0xFFB7955B),
      height: 138,
    ),
    const Book(
      id: 9,
      title: 'Guns, Germs, and Steel',
      author: 'Jared Diamond',
      category: 'History',
      quantity: 3,
      price: 23.0,
      description: 'Factors shaping the fate of human societies.',
      color: Color(0xFF4B6F63),
      height: 149,
    ),
    const Book(
      id: 10,
      title: 'The Alchemist',
      author: 'Paulo Coelho',
      category: 'Novels',
      quantity: 5,
      price: 14.0,
      description: 'Philosophical story about following your path.',
      color: Color(0xFFB9745B),
      height: 136,
    ),
    const Book(
      id: 11,
      title: 'Thinking, Fast and Slow',
      author: 'Daniel Kahneman',
      category: 'Science',
      quantity: 2,
      price: 21.0,
      description: 'How the mind makes judgments and decisions.',
      color: Color(0xFF1F2E3D),
      height: 151,
    ),
    const Book(
      id: 12,
      title: 'A Short History of Everything',
      author: 'Bill Bryson',
      category: 'History',
      quantity: 4,
      price: 20.0,
      description: 'Accessible journey through science and history.',
      color: Color(0xFF537A6E),
      height: 145,
    ),
    const Book(
      id: 13,
      title: 'Brave New World',
      author: 'Aldous Huxley',
      category: 'Novels',
      quantity: 3,
      price: 16.0,
      description: 'Classic futuristic novel about society.',
      color: Color(0xFFC8A96E),
      height: 141,
    ),
    const Book(
      id: 14,
      title: 'Design Patterns',
      author: 'Erich Gamma',
      category: 'Science',
      quantity: 2,
      price: 30.0,
      description: 'Elements of reusable object-oriented software.',
      color: Color(0xFF3A5A6B),
      height: 153,
    ),
    const Book(
      id: 15,
      title: 'SPQR',
      author: 'Mary Beard',
      category: 'History',
      quantity: 3,
      price: 22.0,
      description: 'History of ancient Rome.',
      color: Color(0xFFC47D64),
      height: 146,
    ),
    const Book(
      id: 16,
      title: 'The Kite Runner',
      author: 'Khaled Hosseini',
      category: 'Novels',
      quantity: 4,
      price: 16.5,
      description: 'Story of friendship and redemption.',
      color: Color(0xFF6B8E7E),
      height: 139,
    ),
    const Book(
      id: 17,
      title: 'Brief Answers to Big Questions',
      author: 'Stephen Hawking',
      category: 'Science',
      quantity: 3,
      price: 18.5,
      description: 'Thoughts on major scientific questions.',
      color: Color(0xFF283B4E),
      height: 147,
    ),
    const Book(
      id: 18,
      title: 'The Crusades',
      author: 'Thomas Asbridge',
      category: 'History',
      quantity: 2,
      price: 24.5,
      description: 'Historical account of the Crusades.',
      color: Color(0xFFB7955B),
      height: 150,
    ),
    const Book(
      id: 19,
      title: 'To Kill a Mockingbird',
      author: 'Harper Lee',
      category: 'Novels',
      quantity: 5,
      price: 15.5,
      description: 'Classic novel on justice and empathy.',
      color: Color(0xFF4B6F63),
      height: 143,
    ),
    const Book(
      id: 20,
      title: 'Effective Java',
      author: 'Joshua Bloch',
      category: 'Science',
      quantity: 3,
      price: 28.0,
      description: 'Best practices for Java programming.',
      color: Color(0xFFB9745B),
      height: 149,
    ),
  ];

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
          height: 195,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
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
    final bookColor = book.color ?? colors[book.id % colors.length];
    final bookHeight = book.height ?? 148.0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookDetailsPage(book: book),
          ),
        );
      },
      child: Container(
        width: 48,
        height: bookHeight,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              bookColor.withValues(alpha: 0.92),
              bookColor,
              bookColor.withValues(alpha: 0.85),
            ],
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 6,
              margin: const EdgeInsets.only(top: 8),
              width: 26,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                child: RotatedBox(
                  quarterTurns: 1,
                  child: Center(
                    child: Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              height: 2,
              margin: const EdgeInsets.only(bottom: 10),
              width: 22,
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ],
        ),
      ),
    );
  }
}
