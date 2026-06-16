class Dua {
  final String id;
  final String category;
  final String? title;
  final String arabic;
  final String transliterationKz;
  final String translationKz;
  final List<String> tags;
  final String? audioUrl;
  final String? explanation;

  const Dua({
    required this.id,
    required this.category,
    this.title,
    required this.arabic,
    required this.transliterationKz,
    required this.translationKz,
    required this.tags,
    this.audioUrl,
    this.explanation,
  });

  factory Dua.fromJson(Map<String, dynamic> json) {
    return Dua(
      id: json['id'] as String,
      category: json['category'] as String,
      title: json['title'] as String?,
      arabic: json['arabic'] as String,
      transliterationKz: json['transliteration_kz'] as String,
      translationKz: json['translation_kz'] as String,
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      audioUrl: json['audio_url'] as String?,
      explanation: json['explanation'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'title': title,
      'arabic': arabic,
      'transliteration_kz': transliterationKz,
      'translation_kz': translationKz,
      'tags': tags,
      'audio_url': audioUrl,
      'explanation': explanation,
    };
  }
}
