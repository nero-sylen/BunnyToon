import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engine/plugin_manager.dart';
import '../../engine/plugin_repository.dart';
import '../../models/novel_item.dart';

final homeSelectedTagProvider = StateProvider<String>((Ref ref) => 'Semua');

final homeFeedProvider = FutureProvider.autoDispose<FeedResult>((Ref ref) async {
  final String sourceId = ref.watch(activeSourceIdProvider);
  final String selectedTag = ref.watch(homeSelectedTagProvider);
  final PluginRepository repo = ref.watch(pluginRepositoryProvider);

  if (selectedTag.toLowerCase() == 'semua') {
    return repo.getHome(sourceId);
  }

  final FeedResult filtered = await repo.getCatalog(
    sourceId,
    tag: selectedTag,
    page: 1,
  );
  return FeedResult(
    featured: filtered.items.take(5).toList(),
    items: filtered.items,
    tags: filtered.tags,
    page: filtered.page,
    hasNext: filtered.hasNext,
  );
});
