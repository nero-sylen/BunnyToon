import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_theme.dart';
import '../../data/library_remote_source.dart';
import '../../models/chapter_item.dart';
import '../../models/library_entry.dart';
import '../../models/novel_detail.dart';
import '../../shared/widgets/state_views.dart';
import '../library/library_controller.dart';
import '../reader/reader_screen.dart';
import 'detail_controller.dart';

class DetailScreen extends ConsumerWidget {
  const DetailScreen({
    super.key,
    required this.sourceId,
    required this.idOrUrl,
    this.initialTitle = '',
    this.initialCover = '',
  });

  final String sourceId;
  final String idOrUrl;
  final String initialTitle;
  final String initialCover;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DetailRequest req = DetailRequest(sourceId: sourceId, idOrUrl: idOrUrl);
    final AsyncValue<NovelDetail> detailAsync = ref.watch(novelDetailProvider(req));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          initialTitle.isNotEmpty ? initialTitle : 'Detail Novel',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object e, _) => ErrorStateView(
          message: e.toString(),
          onRetry: () => ref.invalidate(novelDetailProvider(req)),
        ),
        data: (NovelDetail detail) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: detail.cover.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: detail.cover,
                            width: 112,
                            height: 156,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 112,
                            height: 156,
                            color: AppTheme.surface,
                            child: const Icon(LucideIcons.bookOpen, size: 32),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          detail.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          detail.author.isNotEmpty ? detail.author : 'Penulis anonim',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            _MetaPill(label: detail.sourceId.toUpperCase()),
                            _MetaPill(label: detail.status),
                            _MetaPill(label: '${detail.chapters.length} Bab'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: detail.chapters.isEmpty
                          ? null
                          : () {
                              final ChapterItem first = detail.chapters.first;
                              if (first.locked) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Bab pertama terkunci di sumbernya.'),
                                  ),
                                );
                                return;
                              }
                              _openReader(context, detail, first);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(LucideIcons.bookOpen, size: 17),
                      label: const Text('Mulai Baca'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final String? token = await ref.read(authTokenProvider.future);
                      if (token == null || token.isEmpty) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Login dulu di tab Setting buat simpan bookmark.'),
                            ),
                          );
                        }
                        return;
                      }
                      await ref.read(libraryRemoteSourceProvider).upsertBookmark(
                            BookmarkEntry(
                              sourceId: detail.sourceId,
                              novelId: detail.id,
                              title: detail.title,
                              cover: detail.cover,
                              author: detail.author,
                              url: detail.url,
                              totalChapters: detail.chapters.length,
                              status: detail.status,
                            ),
                          );
                      ref.invalidate(bookmarksProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Tersimpan ke Bookmark Neon')),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(LucideIcons.bookmarkPlus, size: 17),
                    label: const Text('Simpan'),
                  ),
                ],
              ),
              if (detail.genres.isNotEmpty) ...<Widget>[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: detail.genres
                      .take(10)
                      .map((String g) => _MetaPill(label: g))
                      .toList(),
                ),
              ],
              if (detail.synopsis.isNotEmpty) ...<Widget>[
                const SizedBox(height: 18),
                const Text(
                  'Sinopsis',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  detail.synopsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.6,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Daftar Bab (${detail.chapters.length})',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ...detail.chapters.map((ChapterItem ch) {
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: const Border(
                    bottom: BorderSide(color: AppTheme.surfaceBorder),
                  ),
                  title: Text(
                    'Bab ${ch.number} — ${ch.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: ch.locked ? AppTheme.textSecondary : AppTheme.textPrimary,
                    ),
                  ),
                  trailing: Icon(
                    ch.locked ? LucideIcons.lock : LucideIcons.chevronRight,
                    size: 16,
                    color: AppTheme.textSecondary,
                  ),
                  onTap: ch.locked
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Chapter ini terkunci/berbayar di sumbernya.'),
                            ),
                          );
                        }
                      : () => _openReader(context, detail, ch),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  void _openReader(BuildContext context, NovelDetail detail, ChapterItem ch) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(
          sourceId: detail.sourceId,
          novelId: detail.id,
          novelTitle: detail.title,
          novelCover: detail.cover,
          chapterIdOrUrl: ch.url.isNotEmpty ? ch.url : ch.id,
          chapterNumber: ch.number,
          chapterTitle: ch.title,
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.surfaceBorder),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}
