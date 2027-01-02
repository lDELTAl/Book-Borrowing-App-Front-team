import 'package:flutter/material.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/routing/app_router.dart';
import '../../../shared/models/book.dart';
import '../../../shared/services/inventory_service.dart';
import '../../../shared/services/book_service.dart';
import '../../../shared/services/library_catalog_repository.dart';
import 'my_orders_page.dart';

class BookDetailsPage extends StatefulWidget {
  final Book book;

  const BookDetailsPage({super.key, required this.book});

  @override
  State<BookDetailsPage> createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage> {
  late Book _book;
  LibraryCatalogRepository? _catalogRepository;
  FavoriteApiService? _favoriteApi;
  bool _loadingBook = true;
  bool _updatingFavorite = false;

  @override
  void initState() {
    super.initState();
    _book = widget.book;
    _catalogRepository = LibraryCatalogRepository.fromConfiguration();
    _favoriteApi = FavoriteApiService.fromConfiguration();
    _loadBookAndFavorites();
    InventoryService.instance.versionNotifier.addListener(_onInventoryChanged);
  }

  Future<void> _loadBookAndFavorites() async {
    final repository = _catalogRepository;
    final favoriteApi = _favoriteApi;
    if (repository == null || favoriteApi == null) {
      if (mounted) setState(() => _loadingBook = false);
      return;
    }
    try {
      final book = await repository.fetchBook(widget.book.id);
      final favorites = await favoriteApi.fetchFavorites();
      if (!mounted) return;
      setState(() {
        _book = book;
        FavoriteService.instance.replaceFavorites(favorites);
        _loadingBook = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingBook = false);
    }
  }

  Future<void> _toggleFavorite(Book book) async {
    final service = _favoriteApi;
    if (service == null || _updatingFavorite) return;
    final wasFavorite = FavoriteService.instance.isFavorite(book.id);
    setState(() => _updatingFavorite = true);
    try {
      if (wasFavorite) {
        await service.removeFavorite(book.id);
        FavoriteService.instance.removeFavorite(book.id);
      } else {
        await service.addFavorite(book.id);
        FavoriteService.instance.addFavorite(book);
      }
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText('Could not update favorite: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingFavorite = false);
    }
  }

  void _onInventoryChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _catalogRepository?.close();
    _favoriteApi?.close();
    InventoryService.instance.versionNotifier
        .removeListener(_onInventoryChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    final availableQuantity = InventoryService.instance.availableQuantity(book);
    final isAvailable = availableQuantity > 0;
    final isFavorite = FavoriteService.instance.isFavorite(book.id);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _loadingBook
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  // Top Bar (Back & Favorite)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _circleIconButton(
                          icon: Icons.arrow_back,
                          onTap: () => AppRouter.pop(context),
                        ),
                        _circleIconButton(
                          icon: isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          iconColor:
                              isFavorite ? AppColors.error : AppColors.primary,
                          onTap: _updatingFavorite
                              ? () {}
                              : () => _toggleFavorite(book),
                        ),
                      ],
                    ),
                  ),

                  // Scrollable Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Book Cover Showcase with Navy Arch
                          Center(
                            child: SizedBox(
                              height: 265,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Container(
                                    width: 260,
                                    height: 200,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(140),
                                        bottom: Radius.circular(16),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    child: Container(
                                      width: 165,
                                      height: 240,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.28),
                                            blurRadius: 18,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: _buildCoverContent(book),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Title
                          Text(
                            book.title,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),

                          const SizedBox(height: 6),

                          // Author
                          Text(
                            book.author,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Category Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              book.category,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Availability & Price Card
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _infoColumn(
                                    label: 'Available',
                                    value: isAvailable
                                        ? '$availableQuantity copies'
                                        : 'Out of stock',
                                    valueColor: isAvailable
                                        ? AppColors.primary
                                        : AppColors.error,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 38,
                                  color: Colors.grey.shade200,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 18),
                                    child: _infoColumn(
                                      label: 'Price',
                                      value:
                                          '\$${book.price.toStringAsFixed(2)}',
                                      valueColor: AppColors.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Description
                          const AppText(
                            'Description',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            book.description,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.6,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Borrow CTA
                  Container(
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: isAvailable
                            ? () {
                                final added = MyOrdersPage.addBook(book);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: AppText(
                                        added
                                            ? 'Borrow request added to My Orders'
                                            : 'No more copies are available',
                                      ),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                              }
                            : null,
                        child: AppText(
                          isAvailable
                              ? 'Add to Borrow Order'
                              : 'Currently Unavailable',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = AppColors.primary,
  }) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }

  Widget _infoColumn({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        AppText(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildCoverContent(Book book) {
    final path = book.imageUrl;
    if (path == null || path.isEmpty) {
      return _fallbackBookCover(book);
    }
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackBookCover(book),
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _fallbackBookCover(book),
    );
  }

  Widget _fallbackBookCover(Book book) {
    final baseColor = book.shelfColor;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseColor,
            baseColor.withValues(alpha: 0.85),
          ],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.55),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.menu_book_rounded,
              color: AppColors.accent,
              size: 30,
            ),
            const SizedBox(height: 14),
            Text(
              book.title,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              book.author,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
