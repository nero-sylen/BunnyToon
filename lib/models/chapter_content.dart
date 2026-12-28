import 'chapter_item.dart';

class ChapterContent {
  final String sourceId;
  final String novelId;
  final String chapterId;
  final String title;
  final List<String> paragraphs;
  final ChapterItem? prevChapter;
  final ChapterItem? nextChapter;

  const ChapterContent({
    required this.sourceId,
    required this.novelId,
    required this.chapterId,
    required this.title,
    required this.paragraphs,
    this.prevChapter,
    this.nextChapter,
  });

  factory ChapterContent.fromJson(Map<String, dynamic> json) {
    final dynamic rawParagraphs = json['paragraphs'];
    final List<String> parsedParagraphs = rawParagraphs is List
        ? rawParagraphs.map((dynamic e) => e.toString()).where((String s) => s.trim().isNotEmpty).toList()
        : <String>[];

    return ChapterContent(
      sourceId: (json['sourceId'] ?? '').toString(),
      novelId: (json['novelId'] ?? '').toString(),
      chapterId: (json['chapterId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      paragraphs: parsedParagraphs,
      prevChapter: json['prevChapter'] is Map<String, dynamic>
          ? ChapterItem.fromJson(json['prevChapter'] as Map<String, dynamic>)
          : null,
      nextChapter: json['nextChapter'] is Map<String, dynamic>
          ? ChapterItem.fromJson(json['nextChapter'] as Map<String, dynamic>)
          : null,
    );
  }
}
