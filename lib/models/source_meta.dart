class SourceMeta {
  final String id;
  final String name;
  final String language;
  final bool supportsSearch;
  final bool supportsPagination;
  final String note;

  const SourceMeta({
    required this.id,
    required this.name,
    required this.language,
    required this.supportsSearch,
    required this.supportsPagination,
    this.note = '',
  });

  factory SourceMeta.fromJson(Map<String, dynamic> json) {
    return SourceMeta(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      language: (json['language'] ?? 'id').toString(),
      supportsSearch: json['supportsSearch'] == true,
      supportsPagination: json['supportsPagination'] == true,
      note: (json['note'] ?? '').toString(),
    );
  }
}
