import 'package:flutter/material.dart';
import '../../../ core/constants/app_strings.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/routing/app_router.dart';
import '../../../shared/models/book.dart';
import '../../../shared/services/book_service.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final api = FavoriteApiService.fromConfiguration();
    if (api == null) {
      setState(() {
        _loading = false;
        _error = 'API address is not configured.';
      });
      return;
    }
    try {
      FavoriteService.instance.replaceFavorites(await api.fetchFavorites());
      if (mounted) setState(() => _error = null);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      api.close();
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.primary),
        title: const AppText(
          'Favorites',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(
              Icons.favorite,
              color: AppColors.primary,
              size: 26,
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder<List<Book>>(
        valueListenable: FavoriteService.instance.favoritesNotifier,
        builder: (context, favorites, _) {
          if (_loading) return const Center(child: CircularProgressIndicator());
          if (_error != null && favorites.isEmpty) {
            return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppText(_error!, textAlign: TextAlign.center)),
              TextButton.icon(
                  onPressed: () {
                    setState(() => _loading = true);
                    _loadFavorites();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const AppText('Try again')),
            ]));
          }
          if (favorites.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 72,
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    const AppText(
                      'No favorite books yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const AppText(
                      'Tap the heart icon on any book to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final book = favorites[index];
              return _FavoriteBookCard(book: book);
            },
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 4, // رقم زر القلب (يبدأ العد من 0)
        onTap: (index) {
          if (index == 0 || index == 1) {
            AppRouter.replaceAndClear(context, AppRouter.userHome);
          } else if (index == 2) {
            AppRouter.replace(context, AppRouter.myOrders);
          } else if (index == 3) {
            AppRouter.replace(context, AppRouter.profile);
          }
          // index == 4 هو الصفحة الحالية (Favorites) فما منعمل شي
        },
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
    );
  }
}

class _FavoriteBookCard extends StatelessWidget {
  final Book book;

  const _FavoriteBookCard({required this.book});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          AppRouter.push(
            context,
            AppRouter.bookDetails,
            arguments: book,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 62,
                  height: 88,
                  child: _buildThumbnail(book),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AppText(
                            book.category,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        AppText(
                          '\$${book.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite, color: AppColors.error),
                onPressed: () async {
                  final api = FavoriteApiService.fromConfiguration();
                  if (api == null) return;
                  try {
                    await api.removeFavorite(book.id);
                    FavoriteService.instance.removeFavorite(book.id);
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                AppText('Could not remove favorite: $error')),
                      );
                    }
                  } finally {
                    api.close();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(Book book) {
    final path = book.imageUrl;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('http')) {
        return Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _colorThumb(book),
        );
      }
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _colorThumb(book),
      );
    }
    return _colorThumb(book);
  }

  Widget _colorThumb(Book book) {
    return Container(
      color: book.shelfColor,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: const Icon(
        Icons.menu_book_rounded,
        color: AppColors.accent,
        size: 26,
      ),
    );
  }
}
