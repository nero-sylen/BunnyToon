import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_theme.dart';
import '../../models/novel_item.dart';
import '../../shared/widgets/novel_card.dart';
import '../../shared/widgets/state_views.dart';
import '../../shared/widgets/tag_filter_bar.dart';
import '../detail/detail_screen.dart';
import 'home_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<FeedResult> feedAsync = ref.watch(homeFeedProvider);
    final String selectedTag = ref.watch(homeSelectedTagProvider);

    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: () async {
        ref.invalidate(homeFeedProvider);
        await ref.read(homeFeedProvider.future);
      },
      child: feedAsync.when(
        loading: () => ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: const <Widget>[
            SizedBox(height: 12),
            LoadingGridView(itemCount: 6),
          ],
        ),
        error: (Object err, StackTrace _) => ListView(
          children: <Widget>[
            const SizedBox(height: 80),
            ErrorStateView(
              message: err.toString(),
              onRetry: () => ref.invalidate(homeFeedProvider),
            ),
          ],
        ),
        data: (FeedResult feed) {
          final List<NovelItem> featured =
              feed.featured.isNotEmpty ? feed.featured : feed.items.take(5).toList();

          return ListView(
            padding: const EdgeInsets.only(bottom: 104),
            children: <Widget>[
              TagFilterBar(
                tags: feed.tags,
                selectedTag: selectedTag,
                onSelected: (String tag) {
                  ref.read(homeSelectedTagProvider.notifier).state = tag;
                },
              ),
              if (featured.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                SizedBox(
                  height: 210,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.78),
                    itemCount: featured.length,
                    itemBuilder: (BuildContext ctx, int idx) {
                      final NovelItem novel = featured[idx];
                      return _FeaturedCard(
                        novel: novel,
                        onTap: () => _openDetail(ctx, novel),
                      );
                    },
                  ),
                ),
              ],
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 18, 16, 10),
                child: Text(
                  'Koleksi Novel',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              if (feed.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: EmptyStateView(
                    title: 'Belum ada novel untuk tag ini',
                    subtitle: 'Coba pilih tag lain atau ganti platform di atas.',
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: feed.items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.64,
                  ),
                  itemBuilder: (BuildContext ctx, int idx) {
                    final NovelItem novel = feed.items[idx];
                    return NovelCard(
                      novel: novel,
                      onTap: () => _openDetail(ctx, novel),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, NovelItem novel) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(
          sourceId: novel.sourceId,
          idOrUrl: novel.sourceId == 'noveltoon' ? novel.url : novel.id,
          initialTitle: novel.title,
          initialCover: novel.cover,
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.novel,
    required this.onTap,
  });

  final NovelItem novel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.surfaceBorder),
            color: AppTheme.surface,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (novel.cover.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: novel.cover,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(
                    LucideIcons.bookOpen,
                    size: 42,
                    color: AppTheme.textSecondary,
                  ),
                ),
              Positioned(
                inset: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        novel.sourceId.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      novel.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
