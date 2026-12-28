import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engine/plugin_repository.dart';
import '../../models/chapter_content.dart';

class ReaderRequest {
  const ReaderRequest({
    required this.sourceId,
    required this.novelId,
    required this.chapterIdOrUrl,
  });

  final String sourceId;
  final String novelId;
  final String chapterIdOrUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReaderRequest &&
          other.sourceId == sourceId &&
          other.novelId == novelId &&
          other.chapterIdOrUrl == chapterIdOrUrl;

  @override
  int get hashCode => Object.hash(sourceId, novelId, chapterIdOrUrl);
}

final readerFontSizeProvider = StateProvider<double>((Ref ref) => 16.5);
final readerThemeModeProvider = StateProvider<String>((Ref ref) => 'light');

final chapterContentProvider = FutureProvider.autoDispose
    .family<ChapterContent, ReaderRequest>((Ref ref, ReaderRequest req) async {
  return ref.watch(pluginRepositoryProvider).getChapter(
        req.sourceId,
        req.chapterIdOrUrl,
        novelId: req.novelId,
      );
});
