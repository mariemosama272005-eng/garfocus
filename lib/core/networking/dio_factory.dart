import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:focus_flow/core/services/local/local_helper.dart';
import 'package:focus_flow/core/utils/app_constans.dart';

class DioFactory {
  static Dio? _dio;

  static Dio get dio {
    if (_dio == null) {
      init();
    }
    return _dio!;
  }

  static void init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: "https://3fzckk7m-7085.euw.devtunnels.ms/",
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Automatically attach token to authenticated requests
    _dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = LocalHelper.getString(AppConstans.userToken);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );

    if (kDebugMode) {
      _dio!.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
        ),
      );
    }
  }
}
