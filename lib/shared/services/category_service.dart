import '../../ core/ network/api_client.dart';
import '../../ core/ network/api_endpoints.dart';
import '../models/category.dart';

class CategoryService {
  const CategoryService({required this.apiClient, required this.endpoints});

  final ApiClient apiClient;
  final ApiEndpoints endpoints;

  Future<List<Category>> fetchCategories({bool authenticated = false}) async {
    final response = await apiClient.get(
      endpoints.path(ApiEndpoints.categories),
      authenticated: authenticated,
    );
    return _records(response)
        .map((record) => Category.fromJson(record))
        .toList();
  }

  Future<Category> createCategory(String name) async {
    final response = await apiClient.post(
      endpoints.path(ApiEndpoints.createCategory),
      body: {'name': name},
      authenticated: true,
    );
    final data = response is Map && response['data'] is Map
        ? response['data']
        : response;
    if (data is Map<String, dynamic>) return Category.fromJson(data);
    if (data is Map) {
      return Category.fromJson(Map<String, dynamic>.from(data));
    }
    throw const FormatException(
        'Expected a JSON category object from the API.');
  }

  List<Map<String, dynamic>> _records(dynamic response) {
    final data = response is Map ? response['data'] : response;
    if (data is! List) {
      throw const FormatException(
          'Expected a list of categories from the API.');
    }
    return data
        .whereType<Map>()
        .map((record) => Map<String, dynamic>.from(record))
        .toList();
  }
}
