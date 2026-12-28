import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engine/plugin_repository.dart';
import '../../models/novel_detail.dart';

class DetailRequest {
  const DetailRequest({required this.sourceId, required this.idOrUrl});

  final String sourceId;
  final String idOrUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DetailRequest &&
          other.sourceId == sourceId &&
          other.idOrUrl == idOrUrl;

  @override
  int get hashCode => Object.hash(sourceId, idOrUrl);
}

final novelDetailProvider = FutureProvider.autoDispose
    .family<NovelDetail, DetailRequest>((Ref ref, DetailRequest req) async {
  return ref.watch(pluginRepositoryProvider).getDetail(req.sourceId, req.idOrUrl);
});
