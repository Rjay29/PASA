class Profile {
  final String id, email, fullName, course, yearLevel, campus;
  final String? avatarUrl;

  const Profile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.course,
    required this.yearLevel,
    required this.campus,
    this.avatarUrl,
  });

  /// "BSIT 3rd year, Main campus"
  String get info => '$course $yearLevel, $campus';

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
        id: m['id'] as String,
        email: (m['email'] as String?) ?? '',
        fullName: (m['full_name'] as String?) ?? '',
        course: (m['course'] as String?) ?? '',
        yearLevel: (m['year_level'] as String?) ?? '',
        campus: (m['campus'] as String?) ?? '',
        avatarUrl: m['avatar_url'] as String?,
      );

  /// Only the fields users may change. id and email come from their login account.
  Map<String, dynamic> toMap() => {
        'full_name': fullName,
        'course': course,
        'year_level': yearLevel,
        'campus': campus,
        'avatar_url': avatarUrl,
      };
}
