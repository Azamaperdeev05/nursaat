class UserStats {
  final int streak;
  final String? lastActiveDate;
  final Map<String, int> duaViewCounts;

  const UserStats({
    this.streak = 0,
    this.lastActiveDate,
    this.duaViewCounts = const {},
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      streak: json['streak'] as int? ?? 0,
      lastActiveDate: json['last_active_date'] as String?,
      duaViewCounts: (json['dua_view_counts'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v as int)) ??
          {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'streak': streak,
      'last_active_date': lastActiveDate,
      'dua_view_counts': duaViewCounts,
    };
  }
}
