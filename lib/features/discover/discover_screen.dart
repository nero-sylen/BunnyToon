import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../models/novel_item.dart';
import '../../shared/widgets/novel_card.dart';
import '../../shared/widgets/state_views.dart';
import '../../shared/widgets/tag_filter_bar.dart';
import '../detail/detail_screen.dart';
import 'discover_controller.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DiscoverState state = ref.watch(discoverControllerProvider);
    final DiscoverController ctrl = ref.read(discoverControllerProvider.notifier);

    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: () => ctrl.loadInitial(),
      child: Column(
        children: <Widget>[
          TagFilterBar(
            tags: state.tags,
            selectedTag: state.selectedTag,
            onSelected: (String tag) => ctrl.loadInitial(tag: tag),
          ),
          Expanded(
            child: state.isLoading
                ? const SingleChildScrollView(child: LoadingGridView(itemCount: 8))
                : state.error != null && state.items.isEmpty
                    ? ErrorStateView(
                        message: state.error!,
                        onRetry: () => ctrl.loadInitial(),
                      )
                    : state.items.isEmpty
                        ? const EmptyStateView(
                            title: 'Katalog kosong',
                            subtitle: 'Tidak ada novel ditemukan untuk filter ini.',
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
                            children: <Widget>[
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: state.items.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.64,
                                ),
                                itemBuilder: (BuildContext ctx, int idx) {
                                  final NovelItem novel = state.items[idx];
                                  return NovelCard(
                                    novel: novel,
                                    onTap: () {
                                      Navigator.of(ctx).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => DetailScreen(
                                            sourceId: novel.sourceId,
                                            idOrUrl: novel.sourceId == 'noveltoon'
                                                ? novel.url
                                                : novel.id,
                                            initialTitle: novel.title,
                                            initialCover: novel.cover,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                              if (state.hasNext) ...<Widget>[
                                const SizedBox(height: 16),
                                Center(
                                  child: OutlinedButton(
                                    onPressed:
                                        state.isLoadingMore ? null : () => ctrl.loadMore(),
                                    child: state.isLoadingMore
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text('Muat lebih banyak'),
                                  ),
                                ),
                              ],
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}
