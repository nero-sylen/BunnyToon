import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/library_remote_source.dart';
import '../../models/chapter_content.dart';
import '../../models/chapter_item.dart';
import '../../models/library_entry.dart';
import '../../shared/widgets/state_views.dart';
import '../library/library_controller.dart';
import 'reader_controller.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({
    super.key,
    required this.sourceId,
    required this.novelId,
    required this.novelTitle,
    required this.novelCover,
    required this.chapterIdOrUrl,
    required this.chapterNumber,
    required this.chapterTitle,
    this.initialScrollOffset = 0,
  });

  final String sourceId;
  final String novelId;
  final String novelTitle;
  final String novelCover;
  final String chapterIdOrUrl;
  final int chapterNumber;
  final String chapterTitle;
  final double initialScrollOffset;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late final ScrollController _scrollController;
  bool _restoredScroll = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _saveProgress();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _saveProgress() async {
    final String? token = await ref.read(authTokenProvider.future);
    if (token == null || token.isEmpty) return;

    final double offset =
        _scrollController.hasClients ? _scrollController.offset : 0;
    try {
      await ref.read(libraryRemoteSourceProvider).upsertHistory(
            HistoryEntry(
              sourceId: widget.sourceId,
              novelId: widget.novelId,
              title: widget.novelTitle,
              cover: widget.novelCover,
              chapterId: widget.chapterIdOrUrl,
              chapterTitle: widget.chapterTitle,
              chapterNumber: widget.chapterNumber,
              scrollOffset: offset,
            ),
          );
    } catch (_) {
      // Abaikan kalau gagal sync sementara; tidak ganggu pembacaan.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ReaderRequest req = ReaderRequest(
      sourceId: widget.sourceId,
      novelId: widget.novelId,
      chapterIdOrUrl: widget.chapterIdOrUrl,
    );
    final AsyncValue<ChapterContent> chapterAsync =
        ref.watch(chapterContentProvider(req));
    final double fontSize = ref.watch(readerFontSizeProvider);
    final String themeMode = ref.watch(readerThemeModeProvider);

    final Color bg = switch (themeMode) {
      'sepia' => const Color(0xFFF5ECD7),
      'dark' => const Color(0xFF14161A),
      _ => Colors.white,
    };
    final Color fg = switch (themeMode) {
      'sepia' => const Color(0xFF3E3022),
      'dark' => const Color(0xFFE5E7EB),
      _ => const Color(0xFF18181B),
    };

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: fg,
        title: Text(
          widget.chapterTitle.isNotEmpty
              ? widget.chapterTitle
              : 'Bab ${widget.chapterNumber}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: fg),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Pengaturan baca',
            icon: Icon(LucideIcons.slidersHorizontal, size: 19, color: fg),
            onPressed: () => _openReaderSettings(context),
          ),
        ],
      ),
      body: chapterAsync.when(
        loading: () => Center(child: CircularProgressIndicator(color: fg)),
        error: (Object e, _) => ErrorStateView(
          message: e.toString(),
          onRetry: () => ref.invalidate(chapterContentProvider(req)),
        ),
        data: (ChapterContent content) {
          if (!_restoredScroll && widget.initialScrollOffset > 0) {
            _restoredScroll = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_scrollController.hasClients) {
                _scrollController.jumpTo(widget.initialScrollOffset);
              }
            });
          }

          return ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
            children: <Widget>[
              Text(
                content.title.isNotEmpty ? content.title : widget.chapterTitle,
                style: TextStyle(
                  fontSize: fontSize + 5,
                  fontWeight: FontWeight.w800,
                  color: fg,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 20),
              ...content.paragraphs.map((String p) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    p,
                    style: TextStyle(
                      fontSize: fontSize,
                      color: fg,
                      height: 1.75,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  if (content.prevChapter != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _navigateChapter(content.prevChapter!),
                        icon: const Icon(LucideIcons.chevronLeft, size: 16),
                        label: const Text('Sebelumnya'),
                      ),
                    ),
                  if (content.prevChapter != null && content.nextChapter != null)
                    const SizedBox(width: 12),
                  if (content.nextChapter != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _navigateChapter(content.nextChapter!),
                        icon: const Icon(LucideIcons.chevronRight, size: 16),
                        label: const Text('Bab Berikutnya'),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _navigateChapter(ChapterItem next) {
    _saveProgress();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(
          sourceId: widget.sourceId,
          novelId: widget.novelId,
          novelTitle: widget.novelTitle,
          novelCover: widget.novelCover,
          chapterIdOrUrl: next.url.isNotEmpty ? next.url : next.id,
          chapterNumber: next.number,
          chapterTitle: next.title,
        ),
      ),
    );
  }

  void _openReaderSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext ctx) {
        return Consumer(
          builder: (BuildContext _, WidgetRef sheetRef, __) {
            final double size = sheetRef.watch(readerFontSizeProvider);
            final String mode = sheetRef.watch(readerThemeModeProvider);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Ukuran Huruf',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Slider(
                      min: 13,
                      max: 26,
                      value: size,
                      onChanged: (double v) {
                        sheetRef.read(readerFontSizeProvider.notifier).state = v;
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Tema Baca',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        ChoiceChip(
                          label: const Text('Terang'),
                          selected: mode == 'light',
                          onSelected: (_) => sheetRef
                              .read(readerThemeModeProvider.notifier)
                              .state = 'light',
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Sepia'),
                          selected: mode == 'sepia',
                          onSelected: (_) => sheetRef
                              .read(readerThemeModeProvider.notifier)
                              .state = 'sepia',
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Gelap'),
                          selected: mode == 'dark',
                          onSelected: (_) => sheetRef
                              .read(readerThemeModeProvider.notifier)
                              .state = 'dark',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
