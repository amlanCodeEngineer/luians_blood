class BloodUser {
  final String id;
  final String name;
  final String email;
  final String bloodGroup;
  final String? photoUrl;

  BloodUser({
    required this.id,
    required this.name,
    required this.email,
    required this.bloodGroup,
    this.photoUrl,
  });

  factory BloodUser.fromMap(Map<String, dynamic> map) => BloodUser(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        bloodGroup: map['blood_group'] as String,
        photoUrl: map['photo_url'] as String?,
      );
}
