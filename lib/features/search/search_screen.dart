import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_theme.dart';
import '../../engine/plugin_manager.dart';
import '../../models/novel_item.dart';
import '../../shared/widgets/novel_card.dart';
import '../../shared/widgets/state_views.dart';
import '../detail/detail_screen.dart';
import 'search_controller.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SearchState state = ref.watch(searchControllerProvider);
    final String activeSource = ref.watch(activeSourceIdProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _textController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: activeSource == 'fizzo'
                ? 'Cari judul atau tempel ID/link Fizzo...'
                : 'Cari judul novel di ${activeSource.toUpperCase()}...',
            border: InputBorder.none,
            hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          onSubmitted: (String value) {
            ref.read(searchControllerProvider.notifier).search(value);
          },
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () {
              ref.read(searchControllerProvider.notifier).search(_textController.text);
            },
            icon: const Icon(LucideIcons.search, size: 20),
          ),
        ],
      ),
      body: state.isLoading
          ? const SingleChildScrollView(child: LoadingGridView(itemCount: 6))
          : state.error != null
              ? ErrorStateView(
                  message: state.error!,
                  onRetry: () => ref
                      .read(searchControllerProvider.notifier)
                      .search(_textController.text),
                )
              : !state.hasSearched
                  ? const EmptyStateView(
                      icon: LucideIcons.search,
                      title: 'Cari novel favoritmu',
                      subtitle: 'Ketik kata kunci lalu tekan tombol search.',
                    )
                  : state.items.isEmpty
                      ? EmptyStateView(
                          title: 'Tidak ditemukan',
                          subtitle: 'Nggak ada hasil untuk "${state.query}".',
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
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
    );
  }
}
