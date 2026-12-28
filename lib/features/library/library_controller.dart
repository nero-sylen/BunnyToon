import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library_remote_source.dart';
import '../../data/secure_storage.dart';
import '../../models/library_entry.dart';

final authTokenProvider = FutureProvider<String?>((Ref ref) async {
  return ref.watch(secureStorageProvider).readToken();
});

final bookmarksProvider =
    FutureProvider.autoDispose<List<BookmarkEntry>>((Ref ref) async {
  final String? token = await ref.watch(authTokenProvider.future);
  if (token == null || token.isEmpty) return <BookmarkEntry>[];
  return ref.watch(libraryRemoteSourceProvider).getBookmarks();
});

final historyProvider =
    FutureProvider.autoDispose<List<HistoryEntry>>((Ref ref) async {
  final String? token = await ref.watch(authTokenProvider.future);
  if (token == null || token.isEmpty) return <HistoryEntry>[];
  return ref.watch(libraryRemoteSourceProvider).getHistory();
});
