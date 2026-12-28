import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chapter_content.dart';
import '../models/novel_detail.dart';
import '../models/novel_item.dart';
import '../models/source_meta.dart';
import 'plugin_manager.dart';

class PluginRepository {
  PluginRepository(this._manager);

  final PluginManager _manager;

  Future<SourceMeta> getMeta(String sourceId) async {
    await _manager.activate(sourceId);
    final Map<String, dynamic> data = await _manager.engine.callPlugin('getMeta');
    return SourceMeta.fromJson(data);
  }

  Future<FeedResult> getHome(String sourceId) async {
    await _manager.activate(sourceId);
    final Map<String, dynamic> data = await _manager.engine.callPlugin('getHome');
    return FeedResult.fromJson(data);
  }

  Future<FeedResult> getCatalog(
    String sourceId, {
    String? tag,
    int page = 1,
  }) async {
    await _manager.activate(sourceId);
    final Map<String, dynamic> data = await _manager.engine.callPlugin(
      'getCatalog',
      <dynamic>[
        <String, dynamic>{
          if (tag != null && tag.isNotEmpty) 'tag': tag,
          'page': page,
        },
      ],
    );
    return FeedResult.fromJson(data);
  }

  Future<FeedResult> getSearch(
    String sourceId, {
    required String query,
    int page = 1,
  }) async {
    await _manager.activate(sourceId);
    final Map<String, dynamic> data = await _manager.engine.callPlugin(
      'getSearch',
      <dynamic>[
        <String, dynamic>{
          'query': query,
          'page': page,
        },
      ],
    );
    return FeedResult.fromJson(data);
  }

  Future<NovelDetail> getDetail(String sourceId, String idOrUrl) async {
    await _manager.activate(sourceId);
    final Map<String, dynamic> data = await _manager.engine.callPlugin(
      'getDetail',
      <dynamic>[idOrUrl],
    );
    return NovelDetail.fromJson(data);
  }

  Future<ChapterContent> getChapter(
    String sourceId,
    String chapterIdOrUrl, {
    String? novelId,
  }) async {
    await _manager.activate(sourceId);
    final Map<String, dynamic> data = await _manager.engine.callPlugin(
      'getChapter',
      <dynamic>[
        chapterIdOrUrl,
        if (novelId != null) novelId,
      ],
    );
    return ChapterContent.fromJson(data);
  }
}

final pluginRepositoryProvider = Provider<PluginRepository>((Ref ref) {
  return PluginRepository(ref.watch(pluginManagerProvider));
});
