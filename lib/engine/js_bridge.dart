import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/html_bridge_helper.dart';

class JsBridge {
  JsBridge({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: AppConstants.networkTimeout,
                receiveTimeout: AppConstants.networkTimeout,
                responseType: ResponseType.plain,
                validateStatus: (int? status) => status != null && status < 600,
              ),
            );

  final Dio _dio;

  Future<String> httpGet(String url, String headersJson) async {
    try {
      Map<String, dynamic> headers = <String, dynamic>{};
      if (headersJson.trim().isNotEmpty) {
        final dynamic decoded = jsonDecode(headersJson);
        if (decoded is Map<String, dynamic>) {
          headers = decoded;
        }
      }

      final Response<String> res = await _dio.get<String>(
        url,
        options: Options(headers: headers),
      );

      final Map<String, String> flatHeaders = <String, String>{};
      res.headers.forEach((String k, List<String> v) {
        flatHeaders[k] = v.join(', ');
      });

      return jsonEncode(<String, dynamic>{
        'status': res.statusCode ?? 500,
        'body': res.data ?? '',
        'headers': flatHeaders,
      });
    } catch (e) {
      return jsonEncode(<String, dynamic>{
        'status': 502,
        'body': e.toString(),
        'headers': <String, String>{},
      });
    }
  }

  String htmlSelect(String html, String selector) {
    return HtmlBridgeHelper.selectToJson(html, selector);
  }

  void log(String message) {
    if (kDebugMode) {
      debugPrint('[QuickJS] $message');
    }
  }
}
