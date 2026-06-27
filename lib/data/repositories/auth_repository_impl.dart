import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_auth_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final LocalAuthDataSource localDataSource;

  AuthRepositoryImpl({required this.localDataSource});

  @override
  Future<bool> login(String username, String password) async {
    if (username == 'admin' && password == 'Pass@123') {
      final user = UserModel(username: username, password: password);
      await localDataSource.saveUser(user);
      return true;
    }

    final localUser = await localDataSource.getUser();
    if (localUser != null && localUser.username == username && localUser.password == password) {
       return true;
    }
    
    return false;
  }

  @override
  Future<User?> getCurrentUser() async {
    return await localDataSource.getUser();
  }

  @override
  Future<bool> updateProfile(User user) async {
    final userModel = UserModel(
      username: user.username,
      password: user.password,
      profilePicturePath: user.profilePicturePath,
    );
    await localDataSource.saveUser(userModel);
    return true;
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearUser();
  }
}
