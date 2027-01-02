import 'package:flutter/foundation.dart';

import '../models/category.dart' as model;
import '../models/book.dart';

enum CatalogLoadState { idle, loading, loaded, error }

/// يحتفظ بحالة الكتب والفئات التي تحملها خدمات الكتالوج من الواجهة البرمجية.
class LibraryCatalogStore {
  LibraryCatalogStore._();

  static final LibraryCatalogStore instance = LibraryCatalogStore._();

  final ValueNotifier<List<Book>> booksNotifier = ValueNotifier<List<Book>>([]);
  final ValueNotifier<List<String>> categoriesNotifier =
      ValueNotifier<List<String>>([]);
  final ValueNotifier<CatalogLoadState> stateNotifier =
      ValueNotifier<CatalogLoadState>(CatalogLoadState.idle);
  final ValueNotifier<String?> errorNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<CatalogLoadState> categoriesStateNotifier =
      ValueNotifier<CatalogLoadState>(CatalogLoadState.idle);
  final ValueNotifier<String?> categoriesErrorNotifier =
      ValueNotifier<String?>(null);
  Map<String, int> _categoryIdsByName = const {};

  List<Book> get books => booksNotifier.value;
  List<String> get categories => categoriesNotifier.value;

  int? categoryIdFor(String name) => _categoryIdsByName[name];

  void setCategoriesLoading() {
    categoriesErrorNotifier.value = null;
    categoriesStateNotifier.value = CatalogLoadState.loading;
  }

  void setCategoriesError(String message) {
    categoriesErrorNotifier.value = message;
    categoriesStateNotifier.value = CatalogLoadState.error;
  }

  void setLoading() {
    errorNotifier.value = null;
    stateNotifier.value = CatalogLoadState.loading;
  }

  void setError(String message) {
    errorNotifier.value = message;
    stateNotifier.value = CatalogLoadState.error;
  }

  void replaceBooks(Iterable<Book> books) {
    booksNotifier.value = List<Book>.unmodifiable(books);
    stateNotifier.value = CatalogLoadState.loaded;
  }

  /// يستبدل أسماء الفئات ويحدّث الربط بين كل اسم ومعرّفه القادم من الخادم.
  void replaceCategories(Iterable<model.Category> categories) {
    final records = categories.toList(growable: false);
    categoriesNotifier.value =
        List<String>.unmodifiable(records.map((category) => category.name));
    _categoryIdsByName = Map<String, int>.unmodifiable({
      for (final category in records) category.name: category.id,
    });
    categoriesErrorNotifier.value = null;
    categoriesStateNotifier.value = CatalogLoadState.loaded;
  }

  void addCategory(model.Category category) {
    if (categories.any(
      (name) => name.toLowerCase() == category.name.toLowerCase(),
    )) {
      return;
    }
    final updated = [...categories, category.name]
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    categoriesNotifier.value = List<String>.unmodifiable(updated);
    _categoryIdsByName = Map<String, int>.unmodifiable({
      ..._categoryIdsByName,
      category.name: category.id,
    });
    categoriesErrorNotifier.value = null;
    categoriesStateNotifier.value = CatalogLoadState.loaded;
  }

  void saveBook(Book book) {
    final updated = List<Book>.from(books);
    final index = updated.indexWhere((item) => item.id == book.id);
    if (index == -1) {
      updated.add(book);
    } else {
      updated[index] = book;
    }
    booksNotifier.value = List<Book>.unmodifiable(updated);
    stateNotifier.value = CatalogLoadState.loaded;
  }

  void removeBook(int id) {
    booksNotifier.value = List<Book>.unmodifiable(
      books.where((book) => book.id != id),
    );
    stateNotifier.value = CatalogLoadState.loaded;
  }
}
