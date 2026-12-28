import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engine/plugin_manager.dart';
import '../../engine/plugin_repository.dart';
import '../../models/novel_item.dart';

class SearchState {
  final String query;
  final List<NovelItem> items;
  final bool isLoading;
  final bool hasSearched;
  final String? error;

  const SearchState({
    this.query = '',
    this.items = const <NovelItem>[],
    this.isLoading = false,
    this.hasSearched = false,
    this.error,
  });

  SearchState copyWith({
    String? query,
    List<NovelItem>? items,
    bool? isLoading,
    bool? hasSearched,
    String? error,
    bool clearError = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      hasSearched: hasSearched ?? this.hasSearched,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SearchController extends StateNotifier<SearchState> {
  SearchController(this._ref) : super(const SearchState());

  final Ref _ref;

  Future<void> search(String rawQuery) async {
    final String query = rawQuery.trim();
    if (query.isEmpty) {
      state = const SearchState();
      return;
    }

    final String sourceId = _ref.read(activeSourceIdProvider);
    state = state.copyWith(
      query: query,
      isLoading: true,
      hasSearched: true,
      clearError: true,
    );

    try {
      final FeedResult res = await _ref.read(pluginRepositoryProvider).getSearch(
            sourceId,
            query: query,
            page: 1,
          );
      state = state.copyWith(items: res.items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final searchControllerProvider =
    StateNotifierProvider.autoDispose<SearchController, SearchState>(
  (Ref ref) => SearchController(ref),
);
