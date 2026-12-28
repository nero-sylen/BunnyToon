import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import 'quickjs_engine.dart';

class PluginInfo {
  final String id;
  final String name;
  final String assetPath;

  const PluginInfo({
    required this.id,
    required this.name,
    required this.assetPath,
  });
}

class PluginManager {
  PluginManager({QuickJsEngine? engine}) : _engine = engine ?? QuickJsEngine();

  final QuickJsEngine _engine;

  static const List<PluginInfo> availablePlugins = <PluginInfo>[
    PluginInfo(
      id: 'fizzo',
      name: 'Fizzo Novel',
      assetPath: 'assets/plugins/fizzo.js',
    ),
    PluginInfo(
      id: 'wattpad',
      name: 'Wattpad',
      assetPath: 'assets/plugins/wattpad.js',
    ),
    PluginInfo(
      id: 'noveltoon',
      name: 'NovelToon',
      assetPath: 'assets/plugins/noveltoon.js',
    ),
  ];

  QuickJsEngine get engine => _engine;

  PluginInfo getById(String sourceId) {
    return availablePlugins.firstWhere(
      (PluginInfo p) => p.id == sourceId,
      orElse: () => availablePlugins.first,
    );
  }

  Future<void> activate(String sourceId) async {
    final PluginInfo info = getById(sourceId);
    await _engine.loadPlugin(info.id, info.assetPath);
  }

  void dispose() {
    _engine.dispose();
  }
}

final activeSourceIdProvider = StateProvider<String>((Ref ref) {
  return AppConstants.defaultSourceId;
});

final pluginManagerProvider = Provider<PluginManager>((Ref ref) {
  final PluginManager manager = PluginManager();
  ref.onDispose(manager.dispose);
  return manager;
});
