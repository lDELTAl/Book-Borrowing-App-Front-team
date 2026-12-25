import 'package:flutter/foundation.dart';
import '../../ core/ network/api_client.dart';
import '../../ core/ network/api_endpoints.dart';
import '../models/book.dart';

class BookApiService {
  const BookApiService({required this.apiClient, required this.endpoints});

  final ApiClient apiClient;
  final ApiEndpoints endpoints;

  Future<List<Book>> fetchBooks({
    bool authenticated = false,
    int limit = 100,
  }) async {
    final books = <Book>[];
    var page = 1;
    var lastPage = 1;

    do {
      final response = await apiClient.get(
        endpoints.path(ApiEndpoints.books),
        query: {'page': '$page', 'limit': '$limit'},
        authenticated: authenticated,
      );
      final data = response is Map ? response['data'] : response;
      if (data is! List) {
        throw const FormatException('Expected a list of books from the API.');
      }
      books.addAll(data
          .whereType<Map>()
          .map((record) => Book.fromJson(Map<String, dynamic>.from(record))));

      final pagination = response is Map ? response['pagination'] : null;
      final pages = pagination is Map ? pagination['pages'] : null;
      lastPage = pages == null ? page : _asInt(pages);
      page++;
    } while (page <= lastPage);

    return books;
  }

  Future<Book> createBook(Book book) async {
    final response = await apiClient.post(
      endpoints.path(ApiEndpoints.createBook),
      body: book.toJson(),
      authenticated: true,
    );
    return Book.fromJson(_asMap(response));
  }

  Future<Book> updateBook(Book book) async {
    final response = await apiClient.patch(
      endpoints.path(
        ApiEndpoints.updateBook,
        parameters: {'id': book.id.toString()},
      ),
      body: book.toJson(),
      authenticated: true,
    );
    return Book.fromJson(_asMap(response));
  }

  Map<String, dynamic> _asMap(dynamic response) {
    final data = response is Map && response['data'] is Map
        ? response['data']
        : response;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const FormatException('Expected a JSON book object from the API.');
  }

  int _asInt(dynamic value) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? 1;
}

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
    favoritesNotifier.value = favorites.where((b) => b.id != bookId).toList();
  }
}
