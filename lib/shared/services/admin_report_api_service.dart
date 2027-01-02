import '../../ core/ network/api_client.dart';
import '../../ core/ network/api_configuration.dart';
import '../../ core/ network/api_endpoints.dart';
import '../../ core/storage/token_storage.dart';
import '../models/admin_report_summary.dart';

class AdminReportApiService {
  const AdminReportApiService({
    required ApiClient apiClient,
    required ApiEndpoints endpoints,
  })  : _apiClient = apiClient,
        _endpoints = endpoints;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;

  static AdminReportApiService? fromConfiguration({
    TokenStorage? tokenStorage,
  }) {
    final baseUri = ApiConfiguration.baseUri;
    if (baseUri == null) return null;

    return AdminReportApiService(
      apiClient: ApiClient(
        baseUri: baseUri,
        tokenStorage: tokenStorage ?? TokenStorage(),
      ),
      endpoints: ApiConfiguration.endpoints,
    );
  }

  /// يجلب ملخص التقرير للفترة المحددة ويتحقق من شكل البيانات قبل عرضها.
  Future<AdminReportSummary> fetchSummary({
    required DateTime from,
    required DateTime to,
  }) async {
    final payload = await _apiClient.get(
      _endpoints.path(ApiEndpoints.adminReportSummary),
      query: {
        'from': _formatDate(from),
        'to': _formatDate(to),
      },
      authenticated: true,
    );

    if (payload is Map && payload['success'] == false) {
      throw ApiException(
        payload['message']?.toString() ?? 'The report request failed.',
        details: payload['errors'],
      );
    }

    final data = payload is Map && payload.containsKey('data')
        ? payload['data']
        : payload;
    if (data is! Map) {
      throw const ApiException(
        'The server returned an invalid report response.',
      );
    }

    try {
      return AdminReportSummary.fromJson(Map<String, dynamic>.from(data));
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  void close() => _apiClient.close();

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
