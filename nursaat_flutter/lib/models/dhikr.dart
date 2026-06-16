class Dhikr {
  final String id;
  final String text;
  final int target;
  final bool isCustom;

  const Dhikr({
    required this.id,
    required this.text,
    required this.target,
    required this.isCustom,
  });

  factory Dhikr.fromJson(Map<String, dynamic> json) {
    return Dhikr(
      id: json['id'] as String,
      text: json['text'] as String,
      target: json['target'] as int,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'target': target,
      'isCustom': isCustom,
    };
  }
}
