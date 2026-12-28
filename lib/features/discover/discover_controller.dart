import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engine/plugin_manager.dart';
import '../../engine/plugin_repository.dart';
import '../../models/novel_item.dart';

class DiscoverState {
  final String selectedTag;
  final int page;
  final List<String> tags;
  final List<NovelItem> items;
  final bool hasNext;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const DiscoverState({
    this.selectedTag = 'Semua',
    this.page = 1,
    this.tags = const <String>['Semua'],
    this.items = const <NovelItem>[],
    this.hasNext = false,
    this.isLoading = true,
    this.isLoadingMore = false,
    this.error,
  });

  DiscoverState copyWith({
    String? selectedTag,
    int? page,
    List<String>? tags,
    List<NovelItem>? items,
    bool? hasNext,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return DiscoverState(
      selectedTag: selectedTag ?? this.selectedTag,
      page: page ?? this.page,
      tags: tags ?? this.tags,
      items: items ?? this.items,
      hasNext: hasNext ?? this.hasNext,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class DiscoverController extends StateNotifier<DiscoverState> {
  DiscoverController(this._ref) : super(const DiscoverState()) {
    _ref.listen<String>(activeSourceIdProvider, (_, __) {
      loadInitial(tag: 'Semua');
    });
    loadInitial();
  }

  final Ref _ref;

  Future<void> loadInitial({String? tag}) async {
    final String activeTag = tag ?? state.selectedTag;
    final String sourceId = _ref.read(activeSourceIdProvider);
    state = state.copyWith(
      selectedTag: activeTag,
      page: 1,
      isLoading: true,
      clearError: true,
    );

    try {
      final FeedResult res = await _ref.read(pluginRepositoryProvider).getCatalog(
            sourceId,
            tag: activeTag.toLowerCase() == 'semua' ? null : activeTag,
            page: 1,
          );
      state = state.copyWith(
        items: res.items,
        tags: res.tags,
        page: 1,
        hasNext: res.hasNext,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasNext) return;
    final String sourceId = _ref.read(activeSourceIdProvider);
    final int nextPage = state.page + 1;
    state = state.copyWith(isLoadingMore: true);

    try {
      final FeedResult res = await _ref.read(pluginRepositoryProvider).getCatalog(
            sourceId,
            tag: state.selectedTag.toLowerCase() == 'semua' ? null : state.selectedTag,
            page: nextPage,
          );
      state = state.copyWith(
        items: <NovelItem>[...state.items, ...res.items],
        page: nextPage,
        hasNext: res.hasNext,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }
}

final discoverControllerProvider =
    StateNotifierProvider<DiscoverController, DiscoverState>(
  (Ref ref) => DiscoverController(ref),
);
