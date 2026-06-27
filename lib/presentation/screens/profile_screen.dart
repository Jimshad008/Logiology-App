import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../../core/theme.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final ProfileController profileController = Get.find<ProfileController>();
  final AuthController authController = Get.find<AuthController>();

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void _showImagePickerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 24.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Text('Update Photo', style: Theme.of(context).textTheme.displayMedium),
              SizedBox(height: 24.h),
              _buildPickerOption(
                context, 
                icon: Icons.camera_alt_rounded, 
                label: 'Take a picture', 
                onTap: () {
                  Get.back();
                  profileController.pickImage(ImageSource.camera);
                }
              ),
              SizedBox(height: 12.h),
              _buildPickerOption(
                context, 
                icon: Icons.photo_library_rounded, 
                label: 'Choose from gallery', 
                onTap: () {
                  Get.back();
                  profileController.pickImage(ImageSource.gallery);
                }
              ),
              SizedBox(height: 24.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPickerOption(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppTheme.slateGrey.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                ]
              ),
              child: Icon(icon, color: AppTheme.primaryColor),
            ),
            SizedBox(width: 16.w),
            Text(label, style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            Icon(Icons.chevron_right_rounded, color: AppTheme.slateGrey.withOpacity(0.3)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ever(profileController.isEditing, (isEditing) {
      if (isEditing) {
        final user = authController.currentUser.value;
        if (user != null) {
          usernameController.text = user.username;
          passwordController.text = user.password;
          profileController.selectedImagePath.value = user.profilePicturePath ?? '';
        }
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      body: Obx(() {
        final user = authController.currentUser.value;
        if (user == null) return const Center(child: Text('Not logged in'));

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120.h,
              backgroundColor: AppTheme.surfaceColor,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: EdgeInsets.only(left: 24.w, bottom: 16.h),
                title: Text(
                  'Profile',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
              actions: [
                IconButton(
                  padding: EdgeInsets.only(right: 16.w),
                  icon: Icon(Icons.logout_rounded, color: AppTheme.errorColor),
                  onPressed: () => authController.logout(),
                )
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  children: [
                    Center(
                      child: GestureDetector(
                        onTap: profileController.isEditing.value ? () => _showImagePickerBottomSheet(context) : null,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 130.r,
                              height: 130.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [AppTheme.primaryColor, Color(0xFFFCA5A5)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withOpacity(0.25),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  )
                                ],
                              ),
                            ),
                            Container(
                              width: 120.r,
                              height: 120.r,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                              child: ClipOval(
                                child: (profileController.selectedImagePath.value.isNotEmpty)
                                    ? Image.file(File(profileController.selectedImagePath.value), fit: BoxFit.cover)
                                    : (user.profilePicturePath != null && user.profilePicturePath!.isNotEmpty)
                                        ? Image.file(File(user.profilePicturePath!), fit: BoxFit.cover)
                                        : Icon(Icons.person_rounded, size: 60.sp, color: AppTheme.slateGrey.withOpacity(0.2)),
                              ),
                            ),
                            if (profileController.isEditing.value)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: EdgeInsets.all(10.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      )
                                    ],
                                  ),
                                  child: Icon(Icons.edit_rounded, color: AppTheme.primaryColor, size: 20.sp),
                                ),
                              )
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 48.h),
                    if (!profileController.isEditing.value) ...[
                      _buildInfoCard(context, 'Username', user.username, Icons.alternate_email_rounded),
                      SizedBox(height: 16.h),
                      _buildInfoCard(context, 'Password', '••••••••', Icons.lock_outline_rounded),
                      SizedBox(height: 48.h),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: profileController.toggleEdit,
                          child: const Text('Edit Profile'),
                        ),
                      )
                    ] else ...[
                      TextFormField(
                        controller: usernameController,
                        style: Theme.of(context).textTheme.bodyLarge,
                        decoration: InputDecoration(
                          labelText: 'Username',
                          prefixIcon: Icon(Icons.alternate_email_rounded, color: AppTheme.slateGrey.withOpacity(0.5)),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        style: Theme.of(context).textTheme.bodyLarge,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline_rounded, color: AppTheme.slateGrey.withOpacity(0.5)),
                        ),
                      ),
                      SizedBox(height: 48.h),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                profileController.toggleEdit();
                                profileController.selectedImagePath.value = '';
                              },
                              child: const Text('Cancel'),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                profileController.saveProfile(usernameController.text, passwordController.text);
                              },
                              child: const Text('Save Changes'),
                            ),
                          ),
                        ],
                      )
                    ]
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildInfoCard(BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(color: AppTheme.slateGrey.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.slateGrey),
          ),
          SizedBox(width: 20.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodyMedium),
                SizedBox(height: 4.h),
                Text(value, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          )
        ],
      ),
    );
  }
}
