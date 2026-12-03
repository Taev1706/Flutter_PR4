import 'package:dio/dio.dart';

import '../api_key.dart' as config;

class ApiInterceptor extends Interceptor {
  static const apiKey = config.apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-Api-Key'] = apiKey;
    handler.next(options);
  }
}
