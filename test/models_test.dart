import 'package:flutter_test/flutter_test.dart';

import 'package:bunnytoon/models/chapter_content.dart';
import 'package:bunnytoon/models/library_entry.dart';
import 'package:bunnytoon/models/novel_detail.dart';
import 'package:bunnytoon/models/novel_item.dart';
import 'package:bunnytoon/models/source_meta.dart';

void main() {
  group('SourceMeta', () {
    test('parse dari JSON kontrak plugin', () {
      final SourceMeta meta = SourceMeta.fromJson(<String, dynamic>{
        'id': 'fizzo',
        'name': 'Fizzo Novel',
        'language': 'id',
        'supportsSearch': true,
        'supportsPagination': false,
        'note': 'Katalog publik terindeks',
      });

      expect(meta.id, 'fizzo');
      expect(meta.name, 'Fizzo Novel');
      expect(meta.language, 'id');
      expect(meta.supportsSearch, true);
      expect(meta.supportsPagination, false);
      expect(meta.note, 'Katalog publik terindeks');
    });
  });

  group('NovelItem & FeedResult', () {
    test('parse NovelItem dan toJson konsisten', () {
      final NovelItem item = NovelItem.fromJson(<String, dynamic>{
        'sourceId': 'wattpad',
        'id': '387647724',
        'title': 'Sisakan Aku Cinta',
        'author': 'sofiaaroses',
        'cover': 'https://example.com/cover.jpg',
        'synopsis': 'Sinopsis singkat.',
        'genres': <String>['Romance', 'Drama'],
        'totalChapters': 25,
        'reads': '12000',
        'status': 'Tamat',
        'rating': '4.8',
        'url': 'https://www.wattpad.com/story/387647724',
      });

      expect(item.sourceId, 'wattpad');
      expect(item.id, '387647724');
      expect(item.genres, <String>['Romance', 'Drama']);
      expect(item.totalChapters, 25);

      final Map<String, dynamic> roundTrip = item.toJson();
      expect(roundTrip['title'], 'Sisakan Aku Cinta');
      expect(roundTrip['status'], 'Tamat');
    });

    test('FeedResult default tags berisi Semua saat kosong', () {
      final FeedResult feed = FeedResult.fromJson(<String, dynamic>{
        'items': >[],
        'tags': <String>[],
      });

      expect(feed.items, isEmpty);
      expect(feed.tags, <String>['Semua']);
      expect(feed.page, 1);
      expect(feed.hasNext, false);
    });
  });

  group('NovelDetail', () {
    test('totalChapters fallback ke jumlah chapters saat 0', () {
      final NovelDetail detail = NovelDetail.fromJson(<String, dynamic>{
        'sourceId': 'noveltoon',
        'id': '123',
        'title': 'Judul Test',
        'totalChapters': 0,
        'chapters': >[
          <String, dynamic>{
            'id': '1',
            'number': 1,
            'title': 'Prolog',
            'locked': false,
            'url': 'https://noveltoon.mobi/id/watch/123/1',
          },
          <String, dynamic>{
            'id': '2',
            'number': 2,
            'title': 'Bab 1',
            'locked': true,
            'url': 'https://noveltoon.mobi/id/watch/123/2',
          },
        ],
      });

      expect(detail.totalChapters, 2);
      expect(detail.chapters.length, 2);
      expect(detail.chapters[1].locked, true);
    });
  });

  group('ChapterContent', () {
    test('memfilter paragraf kosong dan parse nextChapter', () {
      final ChapterContent content = ChapterContent.fromJson(<String, dynamic>{
        'sourceId': 'fizzo',
        'novelId': '7834254143144328446',
        'chapterId': '999',
        'title': 'Bab 1',
        'paragraphs': <String>['Paragraf pertama.', '   ', 'Paragraf kedua.'],
        'nextChapter': <String, dynamic>{
          'id': '1000',
          'number': 2,
          'title': 'Bab 2',
          'locked': false,
          'url': '7834254143144328446:1000',
        },
      });

      expect(content.paragraphs.length, 2);
      expect(content.nextChapter, isNotNull);
      expect(content.nextChapter!.number, 2);
    });
  });

  group('Library & Settings models', () {
    test('BookmarkEntry menerima snake_case dari API Neon', () {
      final BookmarkEntry entry = BookmarkEntry.fromJson(<String, dynamic>{
        'source_id': 'fizzo',
        'novel_id': '7834254143144328446',
        'title': 'Novel Test',
        'cover': '',
        'author': 'Hann',
        'url': 'https://fizzo.org/page/share/?bid=7834254143144328446',
        'total_chapters': 10,
        'status': 'Ongoing',
      });

      expect(entry.sourceId, 'fizzo');
      expect(entry.novelId, '7834254143144328446');
      expect(entry.totalChapters, 10);

      final Map<String, dynamic> payload = entry.toApiPayload();
      expect(payload['sourceId'], 'fizzo');
      expect(payload['novelId'], '7834254143144328446');
    });

    test('HistoryEntry menerima snake_case dan toApiPayload camelCase', () {
      final HistoryEntry history = HistoryEntry.fromJson(<String, dynamic>{
        'source_id': 'wattpad',
        'novel_id': '387647724',
        'title': 'Sisakan Aku Cinta',
        'cover': '',
        'chapter_id': '1507896513',
        'chapter_title': 'Prolog',
        'chapter_number': 1,
        'scroll_offset': 240.5,
      });

      expect(history.scrollOffset, 240.5);
      expect(history.toApiPayload()['chapterId'], '1507896513');
    });

    test('UserSettingsModel copyWith bekerja normal', () {
      const UserSettingsModel base = UserSettingsModel();
      final UserSettingsModel updated = base.copyWith(
        activeSource: 'wattpad',
        readerTheme: 'sepia',
        fontSize: 18,
      );

      expect(updated.activeSource, 'wattpad');
      expect(updated.readerTheme, 'sepia');
      expect(updated.fontSize, 18);
      expect(updated.lineHeight, 1.7);
    });
  });
}
