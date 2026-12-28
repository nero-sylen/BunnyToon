class NovelItem {
  final String sourceId;
  final String id;
  final String title;
  final String author;
  final String cover;
  final String synopsis;
  final List<String> genres;
  final int totalChapters;
  final String? reads;
  final String status;
  final String? rating;
  final String url;

  const NovelItem({
    required this.sourceId,
    required this.id,
    required this.title,
    required this.author,
    required this.cover,
    required this.synopsis,
    required this.genres,
    required this.totalChapters,
    this.reads,
    required this.status,
    this.rating,
    required this.url,
  });

  factory NovelItem.fromJson(Map<String, dynamic> json) {
    final dynamic rawGenres = json['genres'];
    final List<String> parsedGenres = rawGenres is List
        ? rawGenres.map((dynamic e) => e.toString()).where((String s) => s.isNotEmpty).toList()
        : <String>[];

    return NovelItem(
      sourceId: (json['sourceId'] ?? '').toString(),
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? 'Anonim').toString(),
      cover: (json['cover'] ?? '').toString(),
      synopsis: (json['synopsis'] ?? '').toString(),
      genres: parsedGenres,
      totalChapters: int.tryParse((json['totalChapters'] ?? '0').toString()) ?? 0,
      reads: json['reads']?.toString(),
      status: (json['status'] ?? 'Ongoing').toString(),
      rating: json['rating']?.toString(),
      url: (json['url'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'sourceId': sourceId,
      'id': id,
      'title': title,
      'author': author,
      'cover': cover,
      'synopsis': synopsis,
      'genres': genres,
      'totalChapters': totalChapters,
      'reads': reads,
      'status': status,
      'rating': rating,
      'url': url,
    };
  }
}

class FeedResult {
  final List<NovelItem> featured;
  final List<NovelItem> items;
  final List<String> tags;
  final int page;
  final bool hasNext;

  const FeedResult({
    this.featured = const <NovelItem>[],
    required this.items,
    this.tags = const <String>['Semua'],
    this.page = 1,
    this.hasNext = false,
  });

  factory FeedResult.fromJson(Map<String, dynamic> json) {
    List<NovelItem> parseList(dynamic raw) {
      if (raw is! List) return <NovelItem>[];
      return raw
          .whereType>()
          .map(NovelItem.fromJson)
          .toList();
    }

    final dynamic rawTags = json['tags'];
    final List<String> parsedTags = rawTags is List
        ? rawTags.map((dynamic e) => e.toString()).where((String s) => s.isNotEmpty).toList()
        : <String>['Semua'];

    return FeedResult(
      featured: parseList(json['featured']),
      items: parseList(json['items']),
      tags: parsedTags.isEmpty ? <String>['Semua'] : parsedTags,
      page: int.tryParse((json['page'] ?? '1').toString()) ?? 1,
      hasNext: json['hasNext'] == true,
    );
  }
}
