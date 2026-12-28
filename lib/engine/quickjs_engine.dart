import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_qjs/flutter_qjs.dart';

import 'js_bridge.dart';

class QuickJsEngine {
  QuickJsEngine({JsBridge? bridge}) : _bridge = bridge ?? JsBridge();

  final JsBridge _bridge;
  FlutterQjs? _runtime;
  String? _loadedSourceId;

  Future<void> _ensureInitialized() async {
    if (_runtime != null) return;
    final FlutterQjs qjs = FlutterQjs();
    qjs.dispatch();

    final dynamic setToGlobal = qjs.evaluate(
      '''
      (function(httpGetFn, htmlSelectFn, logFn) {
        globalThis.__httpGet = httpGetFn;
        globalThis.__htmlSelect = htmlSelectFn;
        globalThis.__log = logFn;
      })
      ''',
    );

    if (setToGlobal is JSInvokable) {
      setToGlobal.invoke(<dynamic>[
        (String url, String headersJson) => _bridge.httpGet(url, headersJson),
        (String html, String selector) => _bridge.htmlSelect(html, selector),
        (String msg) => _bridge.log(msg),
      ]);
      setToGlobal.free();
    }

    _runtime = qjs;
  }

  Future<void> loadPlugin(String sourceId, String assetPath) async {
    await _ensureInitialized();
    if (_loadedSourceId == sourceId) return;

    final String script = await rootBundle.loadString(assetPath);
    _runtime!.evaluate(script, name: '<plugin:$sourceId>');
    _loadedSourceId = sourceId;
  }

  Future> callPlugin(
    String method, [
    List<dynamic> args = const <dynamic>[],
  ]) async {
    await _ensureInitialized();
    final String argsJson = jsonEncode(args);
    final String expr = '''
      (function() {
        if (!globalThis.BunnyPlugin || typeof globalThis.BunnyPlugin['$method'] !== 'function') {
          throw new Error('Plugin method $method tidak ditemukan');
        }
        var args = $argsJson;
        var result = globalThis.BunnyPlugin['$method'].apply(null, args);
        return JSON.stringify(result);
      })()
    ''';

    final dynamic raw = _runtime!.evaluate(expr, name: '<call:$method>');
    final String jsonStr = raw?.toString() ?? '{}';
    final dynamic decoded = jsonDecode(jsonStr);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw StateError('Output plugin $method bukan JSON object');
  }

  void dispose() {
    _runtime?.port.close();
    _runtime?.close();
    _runtime = null;
    _loadedSourceId = null;
  }
}
