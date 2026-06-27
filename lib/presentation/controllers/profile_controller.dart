import 'package:get/get.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_controller.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  final UpdateProfileUseCase updateProfileUseCase;
  
  ProfileController({required this.updateProfileUseCase});

  var isEditing = false.obs;
  var selectedImagePath = ''.obs;
  
  final ImagePicker _picker = ImagePicker();

  void toggleEdit() {
    isEditing.value = !isEditing.value;
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        selectedImagePath.value = image.path;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick image');
    }
  }

  Future<void> saveProfile(String newUsername, String newPassword) async {
    final authController = Get.find<AuthController>();
    final currentUser = authController.currentUser.value;
    
    if (currentUser != null) {
      final updatedUser = User(
        username: newUsername.isNotEmpty ? newUsername : currentUser.username,
        password: newPassword.isNotEmpty ? newPassword : currentUser.password,
        profilePicturePath: selectedImagePath.value.isNotEmpty ? selectedImagePath.value : currentUser.profilePicturePath,
      );

      final success = await updateProfileUseCase(updatedUser);
      if (success) {
        authController.currentUser.value = updatedUser;
        isEditing.value = false;
        Get.snackbar('Success', 'Profile updated successfully');
      } else {
        Get.snackbar('Error', 'Failed to update profile');
      }
    }
  }
}
