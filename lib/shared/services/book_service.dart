import 'package:flutter/foundation.dart';
import '../models/book.dart';

class FavoriteService {
  FavoriteService._();
  static final FavoriteService instance = FavoriteService._();

  final ValueNotifier<List<Book>> favoritesNotifier =
  ValueNotifier<List<Book>>([]);

  List<Book> get favorites => favoritesNotifier.value;

  bool isFavorite(int bookId) {
    return favorites.any((book) => book.id == bookId);
  }

  void toggleFavorite(Book book) {
    final updated = List<Book>.from(favorites);
    final index = updated.indexWhere((b) => b.id == book.id);

    if (index >= 0) {
      updated.removeAt(index);
    } else {
      updated.add(book);
    }

    favoritesNotifier.value = updated;
  }

  void removeFavorite(int bookId) {
    favoritesNotifier.value =
        favorites.where((b) => b.id != bookId).toList();
  }
}