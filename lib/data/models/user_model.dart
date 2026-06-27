import '../../domain/entities/user.dart';

class UserModel extends User {
  UserModel({
    required super.username,
    required super.password,
    super.profilePicturePath,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      username: json['username'],
      password: json['password'],
      profilePicturePath: json['profilePicturePath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'profilePicturePath': profilePicturePath,
    };
  }
}
