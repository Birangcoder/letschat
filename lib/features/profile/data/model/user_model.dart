// user_model.dart
class AppUser {
  final String uid;
  final String username;

  AppUser({required this.uid, required this.username});

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      username: map['username'] ?? 'Unknown',
    );
  }
}