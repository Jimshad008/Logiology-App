import 'package:get/get.dart';
import 'package:dio/dio.dart';

import '../data/datasources/local_auth_datasource.dart';
import '../data/datasources/remote_product_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/product_repository_impl.dart';
import '../domain/usecases/auth_usecases.dart';
import '../domain/usecases/product_usecases.dart';
import '../presentation/controllers/auth_controller.dart';
import '../presentation/controllers/product_controller.dart';
import '../presentation/controllers/profile_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {

    Get.lazyPut(
      () => Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 15),

        ),
      ),
      fenix: true,
    );


    Get.lazyPut<LocalAuthDataSource>(
      () => LocalAuthDataSourceImpl(),
      fenix: true,
    );
    Get.lazyPut<RemoteProductDataSource>(
      () => RemoteProductDataSourceImpl(dio: Get.find()),
      fenix: true,
    );

    Get.lazyPut<AuthRepositoryImpl>(
      () => AuthRepositoryImpl(localDataSource: Get.find()),
      fenix: true,
    );
    Get.lazyPut<ProductRepositoryImpl>(
      () => ProductRepositoryImpl(remoteDataSource: Get.find()),
      fenix: true,
    );

    Get.lazyPut(() => LoginUseCase(Get.find<AuthRepositoryImpl>()), fenix: true);
    Get.lazyPut(() => GetCurrentUserUseCase(Get.find<AuthRepositoryImpl>()), fenix: true);
    Get.lazyPut(() => UpdateProfileUseCase(Get.find<AuthRepositoryImpl>()), fenix: true);
    Get.lazyPut(() => LogoutUseCase(Get.find<AuthRepositoryImpl>()), fenix: true);

    Get.lazyPut(() => GetAllProductsUseCase(Get.find<ProductRepositoryImpl>()), fenix: true);
    Get.lazyPut(() => SearchProductsUseCase(Get.find<ProductRepositoryImpl>()), fenix: true);
    Get.lazyPut(() => GetCategoriesUseCase(Get.find<ProductRepositoryImpl>()), fenix: true);

    Get.put(
      AuthController(
        loginUseCase: Get.find(),
        getCurrentUserUseCase: Get.find(),
        logoutUseCase: Get.find(),
      ),
      permanent: true,
    );

    Get.put(
      ProductController(
        getAllProductsUseCase: Get.find(),
        searchProductsUseCase: Get.find(),
        getCategoriesUseCase: Get.find(),
      ),
      permanent: true,
    );

    Get.lazyPut(
      () => ProfileController(updateProfileUseCase: Get.find()),
      fenix: true,
    );
  }
}
