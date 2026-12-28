import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/library_entry.dart';
import 'api_client.dart';

class LibraryRemoteSource {
  LibraryRemoteSource(this._client);

  final ApiClient _client;

  Future<List<BookmarkEntry>> getBookmarks() async {
    final Response> res =
        await _client.dio.get>('/library/bookmarks');
    final dynamic items = res.data?['items'];
    if (items is! List) return <BookmarkEntry>[];
    return items
        .whereType>()
        .map(BookmarkEntry.fromJson)
        .toList();
  }

  Future<void> upsertBookmark(BookmarkEntry entry) async {
    await _client.dio.post>(
      '/library/bookmarks',
      data: entry.toApiPayload(),
    );
  }

  Future<void> removeBookmark(String sourceId, String novelId) async {
    await _client.dio.delete>(
      '/library/bookmarks/$sourceId/$novelId',
    );
  }

  Future<List<HistoryEntry>> getHistory() async {
    final Response> res =
        await _client.dio.get>('/library/history');
    final dynamic items = res.data?['items'];
    if (items is! List) return <HistoryEntry>[];
    return items
        .whereType>()
        .map(HistoryEntry.fromJson)
        .toList();
  }

  Future<void> upsertHistory(HistoryEntry entry) async {
    await _client.dio.post>(
      '/library/history',
      data: entry.toApiPayload(),
    );
  }
}

final libraryRemoteSourceProvider = Provider<LibraryRemoteSource>((Ref ref) {
  return LibraryRemoteSource(ref.watch(apiClientProvider));
});
