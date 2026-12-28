import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_theme.dart';
import '../../data/library_remote_source.dart';
import '../../models/library_entry.dart';
import '../../shared/widgets/state_views.dart';
import '../detail/detail_screen.dart';
import '../reader/reader_screen.dart';
import 'library_controller.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<String?> tokenAsync = ref.watch(authTokenProvider);

    return tokenAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object e, _) => ErrorStateView(message: e.toString()),
      data: (String? token) {
        if (token == null || token.isEmpty) {
          return const EmptyStateView(
            icon: LucideIcons.cloudOff,
            title: 'Belum login ke Neon',
            subtitle: 'Masuk lewat tab Setting biar bookmark & riwayat baca tersimpan.',
          );
        }

        return DefaultTabController(
          length: 2,
          child: Column(
            children: <Widget>[
              const TabBar(
                labelColor: AppTheme.primary,
                unselectedLabelColor: AppTheme.textSecondary,
                indicatorColor: AppTheme.accent,
                tabs: <Widget>[
                  Tab(text: 'Bookmark'),
                  Tab(text: 'Riwayat'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: <Widget>[
                    _BookmarksTab(ref: ref),
                    _HistoryTab(ref: ref),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BookmarksTab extends StatelessWidget {
  const _BookmarksTab({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<BookmarkEntry>> data = ref.watch(bookmarksProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object e, _) => ErrorStateView(
        message: e.toString(),
        onRetry: () => ref.invalidate(bookmarksProvider),
      ),
      data: (List<BookmarkEntry> items) {
        if (items.isEmpty) {
          return const EmptyStateView(
            title: 'Bookmark masih kosong',
            subtitle: 'Simpan novel dari halaman Detail biar gampang dicari lagi.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(bookmarksProvider),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (BuildContext ctx, int idx) {
              final BookmarkEntry b = items[idx];
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppTheme.surfaceBorder),
                ),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: b.cover.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: b.cover,
                          width: 48,
                          height: 64,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 48,
                          height: 64,
                          color: AppTheme.surface,
                          child: const Icon(LucideIcons.bookText, size: 20),
                        ),
                ),
                title: Text(
                  b.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: Text(
                  '${b.sourceId.toUpperCase()} • ${b.totalChapters} Bab',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                trailing: IconButton(
                  icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.redAccent),
                  onPressed: () async {
                    await ref
                        .read(libraryRemoteSourceProvider)
                        .removeBookmark(b.sourceId, b.novelId);
                    ref.invalidate(bookmarksProvider);
                  },
                ),
                onTap: () {
                  Navigator.of(ctx).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DetailScreen(
                        sourceId: b.sourceId,
                        idOrUrl: b.sourceId == 'noveltoon' ? b.url : b.novelId,
                        initialTitle: b.title,
                        initialCover: b.cover,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<HistoryEntry>> data = ref.watch(historyProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object e, _) => ErrorStateView(
        message: e.toString(),
        onRetry: () => ref.invalidate(historyProvider),
      ),
      data: (List<HistoryEntry> items) {
        if (items.isEmpty) {
          return const EmptyStateView(
            title: 'Belum ada riwayat baca',
            subtitle: 'Mulai baca novel, progresmu bakal otomatis kesimpan di Neon.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(historyProvider),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (BuildContext ctx, int idx) {
              final HistoryEntry h = items[idx];
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppTheme.surfaceBorder),
                ),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: h.cover.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: h.cover,
                          width: 48,
                          height: 64,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 48,
                          height: 64,
                          color: AppTheme.surface,
                          child: const Icon(LucideIcons.clock, size: 20),
                        ),
                ),
                title: Text(
                  h.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: Text(
                  'Bab ${h.chapterNumber}: ${h.chapterTitle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                onTap: () {
                  Navigator.of(ctx).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReaderScreen(
                        sourceId: h.sourceId,
                        novelId: h.novelId,
                        novelTitle: h.title,
                        novelCover: h.cover,
                        chapterIdOrUrl: h.chapterId,
                        chapterNumber: h.chapterNumber,
                        chapterTitle: h.chapterTitle,
                        initialScrollOffset: h.scrollOffset,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
