import '../../ core/ network/api_client.dart';
import '../../ core/ network/api_configuration.dart';
import '../../ core/storage/token_storage.dart';
import '../models/book.dart';
import '../models/category.dart';
import 'book_service.dart';
import 'category_service.dart';
import 'library_catalog_store.dart';

/// ينسّق طلبات الكتب والفئات ويحدّث الحالة التي تقرؤها شاشات الفهرس.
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

  /// يحدّث الكتب والفئات بالتوازي، مع حفظ حالة كل قائمة على حدة.
  Future<void> refresh() async {
    await Future.wait<void>([_refreshBooks(), refreshCategories()]);
  }

  Future<List<Book>> searchBooks({String? search, String? category}) =>
      _books.fetchBooks(
        authenticated: true,
        search: search,
        category: category,
      );

  Future<Book> fetchBook(int id) => _books.fetchBook(id);

  Future<void> deleteBook(int id) async {
    await _books.deleteBook(id);
    _catalog.removeBook(id);
  }

  Future<void> _refreshBooks() async {
    _catalog.setLoading();
    try {
      final books = await _books.fetchBooks(authenticated: true);
      _catalog.replaceBooks(books);
    } catch (error) {
      _catalog.setError(_errorMessage(error));
      rethrow;
    }
  }

  Future<void> refreshCategories() async {
    _catalog.setCategoriesLoading();
    try {
      final categories = await _categories.fetchCategories(authenticated: true);
      _catalog.replaceCategories(categories);
    } catch (error) {
      _catalog.setCategoriesError(_errorMessage(error));
      rethrow;
    }
  }

  Future<Category> createCategory(String name) async {
    final category = await _categories.createCategory(name);
    _catalog.addCategory(category);
    return category;
  }

  Future<Book> createBook(Book book) => _books.createBook(book);

  Future<Book> updateBook(Book book) => _books.updateBook(book);

  void close() => _apiClient.close();

  String _errorMessage(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }
}
