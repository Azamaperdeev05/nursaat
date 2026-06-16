enum Gender { male, female, other }

class UserProfile {
  final String name;
  final int? age;
  final Gender? gender;
  final String? avatar;
  final List<String>? goals;

  const UserProfile({
    required this.name,
    this.age,
    this.gender,
    this.avatar,
    this.goals,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String,
      age: json['age'] as int?,
      gender: json['gender'] != null
          ? Gender.values.firstWhere((e) => e.name == json['gender'])
          : null,
      avatar: json['avatar'] as String?,
      goals: (json['goals'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'gender': gender?.name,
      'avatar': avatar,
      'goals': goals,
    };
  }
}
