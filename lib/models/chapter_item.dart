class ChapterItem {
  final String id;
  final int number;
  final String title;
  final bool locked;
  final String url;

  const ChapterItem({
    required this.id,
    required this.number,
    required this.title,
    required this.locked,
    required this.url,
  });

  factory ChapterItem.fromJson(Map<String, dynamic> json) {
    return ChapterItem(
      id: (json['id'] ?? '').toString(),
      number: int.tryParse((json['number'] ?? '0').toString()) ?? 0,
      title: (json['title'] ?? '').toString(),
      locked: json['locked'] == true,
      url: (json['url'] ?? '').toString(),
    );
  }
}
