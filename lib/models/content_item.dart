class ContentItem {
  final int id;
  final String category;
  final String title;
  final String bodyText;
  final int repeatCount;
  final int estimatedSeconds;
  final String? virtueOrTafsir;
  final String? moodTag;

  ContentItem({
    required this.id,
    required this.category,
    required this.title,
    required this.bodyText,
    required this.repeatCount,
    required this.estimatedSeconds,
    this.virtueOrTafsir,
    this.moodTag,
  });

  factory ContentItem.fromMap(Map<String, dynamic> map) {
    return ContentItem(
      id: map['id'] as int,
      category: map['category'] as String,
      title: map['title'] as String,
      bodyText: map['body_text'] as String,
      repeatCount: (map['repeat_count'] as int?) ?? 1,
      estimatedSeconds: (map['estimated_seconds'] as int?) ?? 30,
      virtueOrTafsir: map['virtue_or_tafsir'] as String?,
      moodTag: map['mood_tag'] as String?,
    );
  }
}
