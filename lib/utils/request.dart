import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:get/get.dart' hide Response;
import 'package:live/config/app_config.dart';
import 'package:live/utils/logger_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get_utils/src/extensions/dynamic_extensions.dart';

class BaseResponse<T> {
  final int status;
  final String msg;
  final T? data;

  BaseResponse({required this.status, required this.msg, this.data});

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromData,
  ) {
    return BaseResponse<T>(
      status: json['status'] ?? -1,
      msg: json['msg'] ?? '',
      data: json['data'] != null && fromData != null
          ? fromData(json['data'])
          : json['data'],
    );
  }
}

// class PageData<T> {
//   final List<T> list;
//   final int total;
//
//   PageData({required this.list, required this.total});
//
//   factory PageData.fromJson(Map<String, dynamic> json, T Function(dynamic) fromItem) {
//     final items = (json['list'] as List?) ?? [];
//     return PageData<T>(
//       list: items.map((e) => fromItem(e)).toList(),
//       total: json['total'] ?? 0,
//     );
//   }
// }

class HttpService {
  static final HttpService _instance = HttpService._internal();
  factory HttpService() => _instance;

  late final Dio dio;
  final Logger _logger = AppLogger.create();

  String get baseApi => AppConfig.baseApi;

  HttpService._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseApi,
        connectTimeout: const Duration(seconds: 120),
        receiveTimeout: const Duration(seconds: 120),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: _onResponse,
        onError: _onError,
      ),
    );
  }

  void _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (Get.isRegistered<UserService>()) {
      final AuthService authService = Get.find();
      final token = authService.getToken();
      if (token != null) {
        /// 判断是否有 userService 有才执行
        if (Get.isRegistered<UserService>()) {
          UserService userService = Get.find();
          options.headers['storeId'] = userService.user.value.belongStoreId;
        }

        options.headers['authori-zation'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  void _onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    try {
      if (response.data is Map<String, dynamic>) {
        final base = BaseResponse.fromJson(response.data, (data) => data);
        if (base.status == 200) {
          // // 格式化输出请求信息 
          // final requestInfo = StringBuffer();
          // requestInfo.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
          // requestInfo.writeln('请求地址: ${AppConfig.baseApi}${response.requestOptions.path}');
          // requestInfo.writeln('请求方法: ${response.requestOptions.method}');
          // requestInfo.writeln('请求 token: ${response.requestOptions.headers['authori-zation']}');
          // requestInfo.writeln('请求参数 Param: ${response.requestOptions.queryParameters}');
          // requestInfo.writeln('请求体: ${response.requestOptions.data}');
          // requestInfo.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
          // requestInfo.writeln('返回结果:');
          
          // _logger.i(requestInfo.toString());
          // // 使用 iJson 方法分段输出 JSON 数据
          // _logger.iJson(response.data, tag: 'Response');
          
          response.data = base.data;
          handler.next(response);
        } else {
          // _logError(response, base.msg);
          _handleBusinessError(handler, response, base);
        }
      } else {
        handler.next(response);
      }
    } catch (e) {
      handler.next(response);
    }
  }

  void _onError(DioException error, ErrorInterceptorHandler handler) {
    if (error.response?.statusCode == 401) {
      _handleAuthError();
    }
    handler.next(error);
  }

  void _logError(Response response, String message) {
    final errorInfo = StringBuffer();
    errorInfo.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    errorInfo.writeln('请求失败❌');
    errorInfo.writeln('请求地址: ${response.requestOptions.path}');
    errorInfo.writeln('QueryParameters: ${response.requestOptions.queryParameters}');
    errorInfo.writeln('请求体: ${response.requestOptions.data}');
    errorInfo.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    errorInfo.writeln('返回数据:');
    
    _logger.e(errorInfo.toString());
    _logger.eJson(response.data, tag: 'Error Response');
  }

  void _handleBusinessError(
    ResponseInterceptorHandler handler,
    Response response,
    BaseResponse base,
  ) {
    if (base.status == 410000) {
      _handleAuthError();
    }
    //请求失败
    handler.reject(
      DioException(
        requestOptions: response.requestOptions,
        type: DioExceptionType.unknown,
        message: base.msg,
      ),
    );
    EasyLoading.showError(base.msg);
  }

  void _handleAuthError() {
    _logger.w("认证失败，执行登出操作");
    if (Get.isRegistered<UserService>()) {
      final AuthService authService = Get.find();
      authService.logout();
      Get.offAllNamed(AppRouters.auth_login);
    }
  }

  Future<T?> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    T Function(dynamic)? fromData,
  }) async {
    return _request<T>(
      'GET',
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
      fromData: fromData,
    );
  }

  Future<T?> post<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    T Function(dynamic)? fromData,
  }) async {
    return _request<T>(
      'POST',
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      fromData: fromData,
    );
  }

  Future<T?> put<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    T Function(dynamic)? fromData,
  }) async {
    return _request<T>(
      'PUT',
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      fromData: fromData,
    );
  }

  Future<T?> delete<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    T Function(dynamic)? fromData,
  }) async {
    return _request<T>(
      'DELETE',
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      fromData: fromData,
    );
  }

  Future<T?> _request<T>(
    String method,
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    T Function(dynamic)? fromData,
  }) async {
    options ??= Options();  
    if (fromData != null) {
      options = options.copyWith(
        extra: {...?options.extra, 'fromData': fromData},
      );
    }

    try {
      Response response;
      switch (method) {
        case 'GET':
          response = await dio.get(
            path,
            queryParameters: queryParameters,
            options: options,
            cancelToken: cancelToken,
            onReceiveProgress: onReceiveProgress,
          );
          break;
        case 'POST':
          response = await dio.post(
            path,
            data: data,
            queryParameters: queryParameters,
            options: options,
            cancelToken: cancelToken,
            onSendProgress: onSendProgress,
            onReceiveProgress: onReceiveProgress,
          );
          break;
        case 'PUT':
          response = await dio.put(
            path,
            data: data,
            queryParameters: queryParameters,
            options: options,
            cancelToken: cancelToken,
          );
          break;
        case 'DELETE':
          response = await dio.delete(
            path,
            data: data,
            queryParameters: queryParameters,
            options: options,
            cancelToken: cancelToken,
          );
          break;
        default:
          throw UnsupportedError('Unsupported HTTP method: $method');
      }
      return _processResponseData<T>(response.data, fromData);
    } catch (e) {
      e.printError();
      _logger.e("$method请求失败: $path, 错误: $e");
      throw e;
    }
  }

  T? _processResponseData<T>(
    dynamic responseData,
    T Function(dynamic)? fromData,
  ) {
    try {
      if (fromData != null) {
        if (responseData is Map<String, dynamic> &&
            responseData.containsKey('data')) {
          return fromData(responseData['data']);
        }
        return fromData(responseData);
      }

      if (responseData is T) {
        return responseData;
      } else if (responseData is Map<String, dynamic> &&
          responseData.containsKey('data')) {
        final wrappedData = responseData['data'];
        if (wrappedData is T) {
          return wrappedData;
        }
      }
      return responseData as T?;
    } catch (e) {
      if (e is FormatException) {
        _logger.e("JSON格式错误 - 位置: ${e.offset}, 源: ${e.source}");
      }
      throw e;
    }
  }
}

/// 全局HTTP服务实例
final httpService = HttpService();
