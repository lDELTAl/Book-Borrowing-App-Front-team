import 'package:flutter/foundation.dart';

import '../../ core/ network/api_client.dart';
import '../../ core/ network/api_configuration.dart';
import '../../ core/ network/api_endpoints.dart';
import '../../ core/storage/token_storage.dart';
import '../models/book.dart';

class BookApiService {
  const BookApiService({required this.apiClient, required this.endpoints});

  final ApiClient apiClient;
  final ApiEndpoints endpoints;

  Future<List<Book>> fetchBooks({
    bool authenticated = false,
    int limit = 100,
    String? search,
    String? category,
  }) async {
    final books = <Book>[];
    var page = 1;
    var lastPage = 1;

    do {
      final query = <String, String>{'page': '$page', 'limit': '$limit'};
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }
      if (category != null && category.trim().isNotEmpty && category != 'All') {
        query['category'] = category.trim();
      }
      final response = await apiClient.get(
        endpoints.path(ApiEndpoints.books),
        query: query,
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

  Future<Book> fetchBook(int id) async {
    final response = await apiClient.get(
      endpoints.path(ApiEndpoints.bookDetails, parameters: {'id': '$id'}),
      authenticated: true,
    );
    return Book.fromJson(_asMap(response));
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
      endpoints.path(ApiEndpoints.updateBook,
          parameters: {'id': book.id.toString()}),
      body: {...book.toJson(), 'image_url': book.imageUrl},
      authenticated: true,
    );
    return Book.fromJson(_asMap(response));
  }

  Future<void> deleteBook(int id) async {
    await apiClient.delete(
      endpoints.path(ApiEndpoints.deleteBook, parameters: {'id': '$id'}),
      authenticated: true,
    );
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

class FavoriteApiService {
  const FavoriteApiService({required this.apiClient, required this.endpoints});

  static FavoriteApiService? fromConfiguration({TokenStorage? tokenStorage}) {
    final baseUri = ApiConfiguration.baseUri;
    if (baseUri == null) return null;
    return FavoriteApiService(
      apiClient: ApiClient(
        baseUri: baseUri,
        tokenStorage: tokenStorage ?? TokenStorage(),
      ),
      endpoints: ApiConfiguration.endpoints,
    );
  }

  final ApiClient apiClient;
  final ApiEndpoints endpoints;

  Future<List<Book>> fetchFavorites() async {
    final response = await apiClient.get(
      endpoints.path(ApiEndpoints.favorites),
      authenticated: true,
    );
    final data = _dataFrom(response);
    if (data is! List) {
      throw const ApiException(
          'The server returned an invalid favorites list.');
    }
    return data
        .whereType<Map>()
        .map((record) => Book.fromJson(Map<String, dynamic>.from(record)))
        .toList();
  }

  Future<void> addFavorite(int bookId) async {
    await apiClient.post(
      endpoints.path(ApiEndpoints.favorites),
      body: {'book_id': bookId},
      authenticated: true,
    );
  }

  Future<void> removeFavorite(int bookId) async {
    await apiClient.delete(
      endpoints.path(ApiEndpoints.favorite, parameters: {'id': '$bookId'}),
      authenticated: true,
    );
  }

  void close() => apiClient.close();

  dynamic _dataFrom(dynamic payload) {
    if (payload is Map && payload['success'] == false) {
      throw ApiException(payload['message']?.toString() ?? 'Request failed.');
    }
    return payload is Map && payload.containsKey('data')
        ? payload['data']
        : payload;
  }
}

/// Cached view state only; changes are committed to Laravel by FavoriteApiService.
class FavoriteService {
  FavoriteService._();
  static final FavoriteService instance = FavoriteService._();

  final ValueNotifier<List<Book>> favoritesNotifier =
      ValueNotifier<List<Book>>([]);

  List<Book> get favorites => favoritesNotifier.value;

  bool isFavorite(int bookId) => favorites.any((book) => book.id == bookId);

  void replaceFavorites(Iterable<Book> books) {
    favoritesNotifier.value = List<Book>.unmodifiable(books);
  }

  void addFavorite(Book book) {
    if (isFavorite(book.id)) return;
    favoritesNotifier.value = List<Book>.unmodifiable([...favorites, book]);
  }

  void removeFavorite(int bookId) {
    favoritesNotifier.value = List<Book>.unmodifiable(
      favorites.where((book) => book.id != bookId),
    );
  }
}
