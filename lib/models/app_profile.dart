class AppProfile {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final String role;
  final String status;

  AppProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl = '',
    required this.role,
    required this.status,
  });

  factory AppProfile.fromMap(String uid, Map<dynamic, dynamic> map) {
    return AppProfile(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      role: map['role'] ?? 'user',
      status: map['status'] ?? 'active',
    );
  }
}
