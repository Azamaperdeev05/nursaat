class TutorialStatus {
  final bool home;
  final bool library;
  final bool assistant;
  final bool profile;

  const TutorialStatus({
    this.home = false,
    this.library = false,
    this.assistant = false,
    this.profile = false,
  });

  factory TutorialStatus.fromJson(Map<String, dynamic> json) {
    return TutorialStatus(
      home: json['home'] as bool? ?? false,
      library: json['library'] as bool? ?? false,
      assistant: json['assistant'] as bool? ?? false,
      profile: json['profile'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'home': home,
      'library': library,
      'assistant': assistant,
      'profile': profile,
    };
  }

  TutorialStatus copyWith({
    bool? home,
    bool? library,
    bool? assistant,
    bool? profile,
  }) {
    return TutorialStatus(
      home: home ?? this.home,
      library: library ?? this.library,
      assistant: assistant ?? this.assistant,
      profile: profile ?? this.profile,
    );
  }
}
