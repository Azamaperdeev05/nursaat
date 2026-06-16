class NotificationSettings {
  final bool enabled;
  final String morningTime;
  final String eveningTime;

  const NotificationSettings({
    this.enabled = false,
    this.morningTime = '07:00',
    this.eveningTime = '21:00',
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      enabled: json['enabled'] as bool? ?? false,
      morningTime: json['morning_time'] as String? ?? '07:00',
      eveningTime: json['evening_time'] as String? ?? '21:00',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'morning_time': morningTime,
      'evening_time': eveningTime,
    };
  }

  NotificationSettings copyWith({
    bool? enabled,
    String? morningTime,
    String? eveningTime,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      morningTime: morningTime ?? this.morningTime,
      eveningTime: eveningTime ?? this.eveningTime,
    );
  }
}
