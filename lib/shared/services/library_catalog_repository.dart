import '../../ core/ network/api_client.dart';
import '../../ core/ network/api_configuration.dart';
import '../../ core/storage/token_storage.dart';
import '../models/book.dart';
import 'book_service.dart';
import 'category_service.dart';
import 'library_catalog_store.dart';

/// Coordinates the catalogue APIs and the in-memory view state.
class LibraryCatalogRepository {
  LibraryCatalogRepository._({
    required ApiClient apiClient,
    required LibraryCatalogStore catalog,
  })  : _apiClient = apiClient,
        _catalog = catalog,
        _books = BookApiService(
          apiClient: apiClient,
          endpoints: ApiConfiguration.endpoints,
        ),
        _categories = CategoryService(
          apiClient: apiClient,
          endpoints: ApiConfiguration.endpoints,
        );

  static LibraryCatalogRepository? fromConfiguration({
    TokenStorage? tokenStorage,
    LibraryCatalogStore? catalog,
  }) {
    final baseUri = ApiConfiguration.baseUri;
    if (baseUri == null) return null;

    final apiClient = ApiClient(
      baseUri: baseUri,
      tokenStorage: tokenStorage ?? TokenStorage(),
    );
    return LibraryCatalogRepository._(
      apiClient: apiClient,
      catalog: catalog ?? LibraryCatalogStore.instance,
    );
  }

  final ApiClient _apiClient;
  final LibraryCatalogStore _catalog;
  final BookApiService _books;
  final CategoryService _categories;

  Future<void> refresh() async {
    _catalog.setLoading();
    try {
      final booksFuture = _books.fetchBooks(authenticated: true);
      final categoriesFuture = _categories.fetchCategories(authenticated: true);
      final books = await booksFuture;
      final categories = await categoriesFuture;
      _catalog.replaceCategories(categories);
      _catalog.replaceBooks(books);
    } catch (error) {
      _catalog.setError(_errorMessage(error));
      rethrow;
    }
  }

  Future<Book> createBook(Book book) => _books.createBook(book);

  Future<Book> updateBook(Book book) => _books.updateBook(book);

  void close() => _apiClient.close();

  String _errorMessage(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }
}
