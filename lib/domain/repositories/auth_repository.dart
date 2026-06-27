import '../entities/user.dart';

abstract class AuthRepository {
  Future<bool> login(String username, String password);
  Future<User?> getCurrentUser();
  Future<bool> updateProfile(User user);
  Future<void> logout();
}
