import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../shared/models/book.dart';
import 'book_details_page.dart';
import 'favorites_page.dart';
import 'my_orders_page.dart';
import 'profile_page.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});
  @override
  State<UserHomePage> createState() => _UserHomePageState();
}
class _UserHomePageState extends State<UserHomePage> {
  final categories = ['All', 'Novels', 'Science', 'History'];
  String selected = 'All';
  String searchQuery = '';
  int currentNavIndex = 0;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  final List<Book> books = [
    const Book(
      id: 1,
      title: '1984',
      author: 'George Orwell',
      category: 'Novels',
      quantity: 3,
      price: 15.0,
      description: 'Dystopian novel about surveillance and control.',
      imageUrl: 'assets/images/1984.jpg',
      color: Color(0xFF1F2E3D),
      height: 176,
    ),
    const Book(
      id: 2,
      title: 'Clean Code',
      author: 'Robert C. Martin',
      category: 'Science',
      quantity: 5,
      price: 25.0,
      description: 'A handbook of agile software craftsmanship.',
      color: Colors.deepPurple,
      height: 142,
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
      height: 156,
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
      height: 136,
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
      height: 164,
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
      height: 148,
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
      height: 172,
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
      height: 160,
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
      height: 134,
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
      height: 168,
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
      height: 146,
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
      height: 140,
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
      height: 174,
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
      height: 152,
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
      height: 137,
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
      height: 158,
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
      height: 166,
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
      height: 144,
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
      height: 162,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onBottomNavTap(int index) {
    if (index == 0) {
      setState(() => currentNavIndex = 0);
    } else if (index == 1) {
      setState(() => currentNavIndex = 1);
      FocusScope.of(context).requestFocus(_searchFocusNode);
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MyOrdersPage()),
      );
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
    }
    else if (index == 4) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const favorites_page()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.trim().toLowerCase();

    final filtered = books.where((b) {
      final matchesCategory = selected == 'All' || b.category == selected;
      final matchesSearch = query.isEmpty ||
          b.title.toLowerCase().contains(query) ||
          b.category.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        SystemNavigator.pop();
      },
      child: Scaffold(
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
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: (value) => setState(() => searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search books or categories...',
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 15),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => searchQuery = '');
                    },
                  )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: categories.map((c) {
                  final isSelected = selected == c;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: GestureDetector(
                      onTap: () => setState(() => selected = c),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF537A6E)
                              : const Color(0xFFE6E6E2),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Text(
                          c,
                          style: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFF2D3136),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                child: Text(
                  'No matching books found',
                  style: TextStyle(color: Colors.grey, fontSize: 15),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: (filtered.length / 6).ceil(),
                itemBuilder: (context, index) {
                  return buildShelf(
                    filtered.skip(index * 6).take(6).toList(),
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentNavIndex,
          onTap: _onBottomNavTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.background,
          selectedItemColor: const Color(0xFF537A6E),
          unselectedItemColor: const Color(0xFF2D3136),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              activeIcon: Icon(Icons.search),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              activeIcon: Icon(Icons.shopping_bag),
              label: 'My Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline),
              activeIcon: Icon(Icons.favorite),
              label: 'favorites',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildShelf(List<Book> shelfBooks) {
    return Column(
      children: [
        SizedBox(
          height: 185,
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