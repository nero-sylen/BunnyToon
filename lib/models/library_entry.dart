class BookmarkEntry {
  final String sourceId;
  final String novelId;
  final String title;
  final String cover;
  final String author;
  final String url;
  final int totalChapters;
  final String status;

  const BookmarkEntry({
    required this.sourceId,
    required this.novelId,
    required this.title,
    required this.cover,
    required this.author,
    required this.url,
    required this.totalChapters,
    required this.status,
  });

  factory BookmarkEntry.fromJson(Map<String, dynamic> json) {
    return BookmarkEntry(
      sourceId: (json['source_id'] ?? json['sourceId'] ?? '').toString(),
      novelId: (json['novel_id'] ?? json['novelId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      cover: (json['cover'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      totalChapters: int.tryParse((json['total_chapters'] ?? json['totalChapters'] ?? '0').toString()) ?? 0,
      status: (json['status'] ?? 'Ongoing').toString(),
    );
  }

  Map<String, dynamic> toApiPayload() {
    return <String, dynamic>{
      'sourceId': sourceId,
      'novelId': novelId,
      'title': title,
      'cover': cover,
      'author': author,
      'url': url,
      'totalChapters': totalChapters,
      'status': status,
    };
  }
}

class HistoryEntry {
  final String sourceId;
  final String novelId;
  final String title;
  final String cover;
  final String chapterId;
  final String chapterTitle;
  final int chapterNumber;
  final double scrollOffset;
  final String updatedAt;

  const HistoryEntry({
    required this.sourceId,
    required this.novelId,
    required this.title,
    required this.cover,
    required this.chapterId,
    required this.chapterTitle,
    required this.chapterNumber,
    required this.scrollOffset,
    this.updatedAt = '',
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      sourceId: (json['source_id'] ?? json['sourceId'] ?? '').toString(),
      novelId: (json['novel_id'] ?? json['novelId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      cover: (json['cover'] ?? '').toString(),
      chapterId: (json['chapter_id'] ?? json['chapterId'] ?? '').toString(),
      chapterTitle: (json['chapter_title'] ?? json['chapterTitle'] ?? '').toString(),
      chapterNumber: int.tryParse((json['chapter_number'] ?? json['chapterNumber'] ?? '1').toString()) ?? 1,
      scrollOffset: double.tryParse((json['scroll_offset'] ?? json['scrollOffset'] ?? '0').toString()) ?? 0,
      updatedAt: (json['updated_at'] ?? json['updatedAt'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toApiPayload() {
    return <String, dynamic>{
      'sourceId': sourceId,
      'novelId': novelId,
      'title': title,
      'cover': cover,
      'chapterId': chapterId,
      'chapterTitle': chapterTitle,
      'chapterNumber': chapterNumber,
      'scrollOffset': scrollOffset,
    };
  }
}

class UserSettingsModel {
  final String activeSource;
  final String readerTheme;
  final double fontSize;
  final double lineHeight;

  const UserSettingsModel({
    this.activeSource = 'fizzo',
    this.readerTheme = 'light',
    this.fontSize = 16,
    this.lineHeight = 1.7,
  });

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    return UserSettingsModel(
      activeSource: (json['active_source'] ?? json['activeSource'] ?? 'fizzo').toString(),
      readerTheme: (json['reader_theme'] ?? json['readerTheme'] ?? 'light').toString(),
      fontSize: double.tryParse((json['font_size'] ?? json['fontSize'] ?? '16').toString()) ?? 16,
      lineHeight: double.tryParse((json['line_height'] ?? json['lineHeight'] ?? '1.7').toString()) ?? 1.7,
    );
  }

  Map<String, dynamic> toApiPayload() {
    return <String, dynamic>{
      'activeSource': activeSource,
      'readerTheme': readerTheme,
      'fontSize': fontSize,
      'lineHeight': lineHeight,
    };
  }

  UserSettingsModel copyWith({
    String? activeSource,
    String? readerTheme,
    double? fontSize,
    double? lineHeight,
  }) {
    return UserSettingsModel(
      activeSource: activeSource ?? this.activeSource,
      readerTheme: readerTheme ?? this.readerTheme,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
    );
  }
}
