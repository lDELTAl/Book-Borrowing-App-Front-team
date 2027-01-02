import 'dart:async';
import 'package:flutter/material.dart';
import '../../../ core/constants/app_strings.dart';
import '../../../shared/widgets/app_text.dart';
import 'package:flutter/services.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/ network/api_configuration.dart';
import '../../../ core/routing/app_router.dart';
import '../../../shared/models/book.dart';
import '../../../shared/services/inventory_service.dart';
import '../../../shared/services/library_catalog_store.dart';
import '../../../shared/services/library_catalog_repository.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});
  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage>
    with WidgetsBindingObserver {
  List<String> get categories =>
      ['All', ...LibraryCatalogStore.instance.categories];
  List<Book> get books => LibraryCatalogStore.instance.books;
  LibraryCatalogStore get _catalog => LibraryCatalogStore.instance;
  String selected = 'All';
  String searchQuery = '';
  int currentNavIndex = 0;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  LibraryCatalogRepository? _catalogRepository;
  bool _isRefreshingCatalog = false;
  Timer? _searchDebounce;
  List<Book>? _serverSearchResults;
  int _searchRequestId = 0;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    InventoryService.instance.registerBooks(books);
    LibraryCatalogStore.instance.booksNotifier.addListener(_onCatalogChanged);
    LibraryCatalogStore.instance.categoriesNotifier
        .addListener(_onCatalogChanged);
    LibraryCatalogStore.instance.stateNotifier.addListener(_onCatalogChanged);
    InventoryService.instance.versionNotifier.addListener(_onInventoryChanged);
    _catalogRepository = LibraryCatalogRepository.fromConfiguration();
    if (_catalogRepository == null) {
      _catalog.setError(ApiConfiguration.configurationError);
    } else {
      _loadCatalog();
    }
  }

  Future<void> _loadCatalog() async {
    final repository = _catalogRepository;
    if (repository == null || _isRefreshingCatalog) return;
    _isRefreshingCatalog = true;
    try {
      await repository.refresh();
    } catch (_) {
      // The catalog state keeps the readable error for the empty-state UI.
    } finally {
      _isRefreshingCatalog = false;
    }
  }

  void _scheduleServerSearch() {
    _searchDebounce?.cancel();
    final repository = _catalogRepository;
    if (repository == null) return;
    final requestId = ++_searchRequestId;
    _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;
      setState(() => _isSearching = true);
      try {
        final result = await repository.searchBooks(
          search: searchQuery,
          category: selected,
        );
        if (!mounted || requestId != _searchRequestId) return;
        setState(() {
          _serverSearchResults = result;
          _isSearching = false;
        });
      } catch (_) {
        if (!mounted || requestId != _searchRequestId) return;
        setState(() => _isSearching = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: AppText('Search failed. Please try again.')),
        );
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadCatalog();
  }

  void _onCatalogChanged() {
    InventoryService.instance.registerBooks(books);
    if (mounted) setState(() {});
  }

  void _onInventoryChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchDebounce?.cancel();
    LibraryCatalogStore.instance.booksNotifier
        .removeListener(_onCatalogChanged);
    LibraryCatalogStore.instance.categoriesNotifier
        .removeListener(_onCatalogChanged);
    LibraryCatalogStore.instance.stateNotifier
        .removeListener(_onCatalogChanged);
    InventoryService.instance.versionNotifier
        .removeListener(_onInventoryChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _catalogRepository?.close();
    super.dispose();
  }

  void _onBottomNavTap(int index) {
    if (index == 0) {
      setState(() => currentNavIndex = 0);
    } else if (index == 1) {
      setState(() => currentNavIndex = 1);
      FocusScope.of(context).requestFocus(_searchFocusNode);
    } else if (index == 2) {
      AppRouter.push(context, AppRouter.myOrders);
    } else if (index == 3) {
      AppRouter.push(context, AppRouter.profile);
    } else if (index == 4) {
      AppRouter.push(context, AppRouter.favorites);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.trim().toLowerCase();

    final sourceBooks = _serverSearchResults ?? books;
    final filtered = sourceBooks.map((book) {
      final available = InventoryService.instance.availableQuantity(book);
      return Book(
        id: book.id,
        title: book.title,
        author: book.author,
        category: book.category,
        categoryId: book.categoryId,
        quantity: available,
        price: book.price,
        description: book.description,
        imageUrl: book.imageUrl,
      );
    }).where((b) {
      final matchesCategory = _serverSearchResults != null ||
          selected == 'All' ||
          b.category == selected;
      final matchesSearch = _serverSearchResults != null ||
          query.isEmpty ||
          b.title.toLowerCase().contains(query) ||
          b.category.toLowerCase().contains(query) ||
          b.author.toLowerCase().contains(query);
      return b.quantity > 0 && matchesCategory && matchesSearch;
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
          title: const Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                color: AppColors.primary,
                size: 28,
              ),
              SizedBox(width: 10),
              AppText(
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
                AppRouter.push(context, AppRouter.profile);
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
                onChanged: (value) {
                  setState(() => searchQuery = value);
                  _scheduleServerSearch();
                },
                decoration: InputDecoration(
                  hintText: AppStrings.translateCurrent(
                      'Search books, authors or categories...'),
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 15),
                  prefixIcon: _isSearching
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close,
                              color: Colors.grey, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => searchQuery = '');
                            _scheduleServerSearch();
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: GestureDetector(
                      onTap: () {
                        setState(() => selected = c);
                        _scheduleServerSearch();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF537A6E)
                              : const Color(0xFFE6E6E2),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: c == 'All'
                            ? AppText(
                                c,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF2D3136),
                                  fontWeight: FontWeight.w500,
                                ),
                              )
                            : Text(
                                c,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF2D3136),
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
              child: RefreshIndicator(
                onRefresh: _loadCatalog,
                child: filtered.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.55,
                            child: Center(
                              child: _catalog.stateNotifier.value ==
                                      CatalogLoadState.loading
                                  ? const CircularProgressIndicator()
                                  : _catalog.stateNotifier.value ==
                                          CatalogLoadState.error
                                      ? Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 24),
                                              child: AppText(
                                                _catalog.errorNotifier.value ??
                                                    'Could not load the catalog.',
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 15),
                                              ),
                                            ),
                                            TextButton.icon(
                                              onPressed: _loadCatalog,
                                              icon: const Icon(Icons.refresh),
                                              label: const AppText('Try again'),
                                            ),
                                          ],
                                        )
                                      : AppText(
                                          books.isEmpty
                                              ? 'No books are available yet.'
                                              : 'No matching books found',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              color: Colors.grey, fontSize: 15),
                                        ),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: (filtered.length / 6).ceil(),
                        itemBuilder: (context, index) {
                          return buildShelf(
                            filtered.skip(index * 6).take(6).toList(),
                          );
                        },
                      ),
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
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: AppStrings.translateCurrent('Home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.search),
              activeIcon: const Icon(Icons.search),
              label: AppStrings.translateCurrent('Explore'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.shopping_bag_outlined),
              activeIcon: const Icon(Icons.shopping_bag),
              label: AppStrings.translateCurrent('My Orders'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: AppStrings.translateCurrent('Profile'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.favorite_outline),
              activeIcon: const Icon(Icons.favorite),
              label: AppStrings.translateCurrent('Favorites'),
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
    final bookColor = book.shelfColor;
    final bookHeight = book.shelfHeight;

    return GestureDetector(
      onTap: () {
        AppRouter.push(
          context,
          AppRouter.bookDetails,
          arguments: book,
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
