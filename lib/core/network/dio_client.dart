import 'package:dio/dio.dart';

import '../constants.dart';

/// Dio client with an idempotent mock interceptor for offline-to-online sync.
class DioClient {
  DioClient({
    this.simulateFailure = false,
    Duration latency = const Duration(milliseconds: 350),
  }) {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    )..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            if (options.path != AppConstants.grievancesEndpoint) {
              return handler.next(options);
            }
            if (latency > Duration.zero) await Future<void>.delayed(latency);

            if (simulateFailure) {
              return handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                  message: 'Server unreachable. Tap Retry.',
                ),
              );
            }

            final id = options.headers['X-Idempotency-Key']?.toString();
            if (id == null || id.isEmpty) {
              return handler.reject(
                DioException(
                  requestOptions: options,
                  message: 'Missing client ID',
                ),
              );
            }

            final isDuplicate = !_syncedIds.add(id);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: isDuplicate ? 200 : 201,
                data: {'status': isDuplicate ? 'already_synced' : 'created'},
              ),
            );
          },
        ),
      );
  }

  late final Dio dio;
  bool simulateFailure;
  final Set<String> _syncedIds = <String>{};

  Set<String> get syncedServerIds => Set.unmodifiable(_syncedIds);

  Future<void> uploadGrievance(Map<String, dynamic> payload, String id) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        AppConstants.grievancesEndpoint,
        data: payload,
        options: Options(headers: {'X-Idempotency-Key': id}),
      );
      final code = response.statusCode ?? 500;
      if (code < 200 || code >= 300) {
        throw Exception('Upload failed (HTTP $code)');
      }
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Network error during sync');
    }
  }
}
