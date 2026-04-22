import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/theme/theme_controller.dart';
import 'package:tasky/features/profile/user_details_screen.dart';
import 'package:tasky/features/welcome/welcome_screen.dart';
import 'package:tasky/providers/task_provider.dart';
import 'package:tasky/providers/user_provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.p20,
          vertical: AppSizes.h16,
        ),
        child: Column(
          children: [
            // ── Profile avatar – rebuilds only when profileImage changes ──
            Selector<UserProvider, File?>(
              selector: (_, p) => p.profileImage,
              builder: (context, image, _) => Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 65.r,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    backgroundImage: image == null
                        ? const AssetImage('assets/images/Thumbnail.png')
                        : FileImage(image) as ImageProvider,
                  ),
                  GestureDetector(
                    onTap: () => _showImageSourceDialog(context),
                    child: Container(
                      height: 36.w,
                      width: 36.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.primaryContainer,
                      ),
                      child: Icon(
                        Icons.camera_alt_rounded,
                        color: const Color(0xff15B86C),
                        size: AppSizes.r20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: AppSizes.h20),

            // ── Name & quote – rebuilds when user name/quote changes ───────
            Selector<UserProvider, (String, String)>(
              selector: (_, p) => (p.userName, p.motivationQuote),
              builder: (_, data, _) {
                final (name, quote) = data;
                return Column(
                  children: [
                    Text(
                      name.isEmpty ? 'User' : name,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      quote.isEmpty ? 'Keep going!' : quote,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                );
              },
            ),

            SizedBox(height: AppSizes.h40),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Profile Info',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.none,
                ),
              ),
            ),

            SizedBox(height: AppSizes.h12),

            // ── User Details row ──────────────────────────────────────────
            _buildListTile(
              context: context,
              icon: Icons.person_rounded,
              title: 'User Details',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UserDetailsScreen()),
                );
              },
            ),

            Divider(color: colorScheme.outlineVariant, height: AppSizes.h32),

            // ── Dark Mode toggle ──────────────────────────────────────────
            _buildListTile(
              context: context,
              icon: Icons.dark_mode_rounded,
              title: 'Dark Mode',
              trailing: ValueListenableBuilder<ThemeMode>(
                valueListenable: ThemeController.themeNotifier,
                builder: (context, themeMode, _) {
                  final isDark = themeMode == ThemeMode.dark;
                  return Switch(
                    value: isDark,
                    activeThumbColor: const Color(0xff15B86C),
                    activeTrackColor: const Color(
                      0xff15B86C,
                    ).withValues(alpha: 0.54),
                    inactiveThumbColor: colorScheme.outline,
                    inactiveTrackColor: colorScheme.surfaceContainerHighest,
                    onChanged: (_) => ThemeController.toggleTheme(),
                  );
                },
              ),
            ),

            Divider(color: colorScheme.outlineVariant, height: AppSizes.h32),

            // ── Log Out ───────────────────────────────────────────────────
            _buildListTile(
              context: context,
              icon: Icons.logout_rounded,
              title: 'Log Out',
              onTap: () async {
                final userProvider = context.read<UserProvider>();
                final taskProvider = context.read<TaskProvider>();
                final nav = Navigator.of(context);
                
                await userProvider.logout();
                taskProvider.clearTasks(); // Clear local memory state
                
                nav.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => WelcomeScreen()),
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: colorScheme.onSurface, size: 26.sp),
      title: Text(
        title,
        style: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.none,
        ),
      ),
      trailing:
          trailing ??
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 18.sp,
            color: colorScheme.onSurfaceVariant,
          ),
    );
  }

  Future<File> _saveImageToAppDir(XFile image) async {
    final appDir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'profile_image_$timestamp.png';
    return File(image.path).copy('${appDir.path}/$fileName');
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final userProvider = context.read<UserProvider>();
    
    try {
      final XFile? image = await picker.pickImage(source: source);

      if (image != null) {
        final savedImage = await _saveImageToAppDir(image);
        await userProvider.updateProfileImage(savedImage);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showImageSourceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(context, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}
