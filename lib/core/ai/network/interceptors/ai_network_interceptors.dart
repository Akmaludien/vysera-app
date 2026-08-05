import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class AILoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      print('🌐 [AI Request]: ${options.method} ${options.uri}');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print('✅ [AI Response ${response.statusCode}]: ${response.requestOptions.uri}');
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('❌ [AI Error ${err.response?.statusCode}]: ${err.message} (${err.requestOptions.uri})');
    }
    super.onError(err, handler);
  }
}

class AIRateLimitInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 429) {
      if (kDebugMode) {
        print('⚠️ [AIRateLimitInterceptor]: Rate limit (429) hit. Pausing before retry...');
      }
      await Future.delayed(const Duration(seconds: 2));
    }
    super.onError(err, handler);
  }
}
