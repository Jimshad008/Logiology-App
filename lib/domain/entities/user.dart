class User {
  final String username;
  final String password;
  final String? profilePicturePath;

  User({
    required this.username,
    required this.password,
    this.profilePicturePath,
  });
}
