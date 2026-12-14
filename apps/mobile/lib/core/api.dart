import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// API adresi derleme sırasında verilir: `flutter run --dart-define=API_URL=https://api.rebebek.app`
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:3000');

/// Sunucunun döndürdüğü hata. `code` sabittir ve arayüzde yerelleştirilmiş mesaja çevrilir.
class ApiException implements Exception {
  ApiException(this.code, this.message, [this.status]);
  final String code;
  final String message;
  final int? status;

  @override
  String toString() => 'ApiException($code, $message)';
}

class TokenStore {
  TokenStore(this._storage);
  final FlutterSecureStorage _storage;
  String? access;
  String? refresh;

  Future<void> load() async {
    access = await _storage.read(key: 'access');
    refresh = await _storage.read(key: 'refresh');
  }

  Future<void> save(String a, String r) async {
    access = a;
    refresh = r;
    await _storage.write(key: 'access', value: a);
    await _storage.write(key: 'refresh', value: r);
  }

  Future<void> clear() async {
    access = null;
    refresh = null;
    await _storage.deleteAll();
  }
}

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore(const FlutterSecureStorage()));

final apiProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(tokenStoreProvider)));

class ApiClient {
  ApiClient(this.tokens) {
    dio = Dio(BaseOptions(
      baseUrl: '$apiUrl/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'accept-language': 'tr'},
    ));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final t = tokens.access;
        if (t != null) options.headers['authorization'] = 'Bearer $t';
        handler.next(options);
      },
      onError: (error, handler) async {
        final res = error.response;
        final retried = error.requestOptions.extra['retried'] == true;
        final isRefresh = error.requestOptions.path.startsWith('/auth/');
        if (res?.statusCode == 401 && !retried && !isRefresh && tokens.refresh != null && await _refresh()) {
          final opts = error.requestOptions
            ..extra['retried'] = true
            ..headers['authorization'] = 'Bearer ${tokens.access}';
          try {
            return handler.resolve(await dio.fetch(opts));
          } on DioException catch (e) {
            return handler.next(e);
          }
        }
        handler.next(error);
      },
    ));
  }

  final TokenStore tokens;
  late final Dio dio;
  Future<bool>? _refreshing;

  /// Aynı anda birden fazla istek 401 alırsa tek bir yenileme yapılır.
  Future<bool> _refresh() {
    return _refreshing ??= () async {
      try {
        final res = await Dio(BaseOptions(baseUrl: '$apiUrl/v1'))
            .post<Map<String, dynamic>>('/auth/refresh', data: {'refreshToken': tokens.refresh});
        await tokens.save(res.data!['accessToken'] as String, res.data!['refreshToken'] as String);
        return true;
      } catch (_) {
        await tokens.clear();
        return false;
      } finally {
        _refreshing = null;
      }
    }();
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _wrap(() => dio.get<T>(path, queryParameters: _clean(query)));

  Future<T> post<T>(String path, [Object? body]) => _wrap(() => dio.post<T>(path, data: body));

  Future<T> patch<T>(String path, [Object? body]) => _wrap(() => dio.patch<T>(path, data: body));

  Future<T> put<T>(String path, [Object? body]) => _wrap(() => dio.put<T>(path, data: body));

  Future<T> delete<T>(String path) => _wrap(() => dio.delete<T>(path));

  /// Fotoğraf yükler; sunucu WebP'ye çevirip `{url, thumbUrl}` döner.
  Future<String> uploadImage(List<int> bytes, String filename) async {
    final form = FormData.fromMap({'file': MultipartFile.fromBytes(bytes, filename: filename)});
    final res = await _wrap(() => dio.post<Map<String, dynamic>>('/uploads', data: form));
    return res['url'] as String;
  }

  Future<T> _wrap<T>(Future<Response<T>> Function() call) async {
    try {
      return (await call()).data as T;
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['code'] is String) {
        throw ApiException(data['code'] as String, (data['message'] ?? '') as String, e.response?.statusCode);
      }
      if (e.response == null) throw ApiException('NETWORK', e.message ?? '', null);
      throw ApiException('HTTP_${e.response?.statusCode}', e.message ?? '', e.response?.statusCode);
    }
  }

  static Map<String, dynamic>? _clean(Map<String, dynamic>? q) =>
      q == null ? null : (Map.of(q)..removeWhere((_, v) => v == null || v == ''));
}
