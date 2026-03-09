import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/theme/theme_controller.dart';
import 'package:tasky/features/profile/user_details_screen.dart';
import 'package:tasky/features/welcome/welcome_screen.dart';
import 'package:tasky/providers/user_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            // ── Profile avatar – rebuilds only when profileImage changes ──
            Selector<UserProvider, File?>(
              selector: (_, p) => p.profileImage,
              builder: (context, image, _) => Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 65,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    backgroundImage: image == null
                        ? const AssetImage('assets/images/Thumbnail.png')
                        : FileImage(image) as ImageProvider,
                  ),
                  GestureDetector(
                    onTap: () => _showImageSourceDialog(context),
                    child: Container(
                      height: 36,
                      width: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.primaryContainer,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Color(0xff15B86C),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Name & quote – rebuilds when user name/quote changes ───────
            Selector<UserProvider, (String, String)>(
              selector: (_, p) => (p.userName, p.motivationQuote),
              builder: (_, data, __) {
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
                    const SizedBox(height: 6),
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

            const SizedBox(height: 40),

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

            const SizedBox(height: 12),

            // ── User Details row ──────────────────────────────────────────
            _buildListTile(
              context: context,
              icon: Icons.person_rounded,
              title: 'User Details',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UserDetailsScreen(),
                  ),
                );
              },
            ),

            Divider(color: colorScheme.outlineVariant, height: 32),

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
                    activeTrackColor:
                        const Color(0xff15B86C).withValues(alpha: 0.54),
                    inactiveThumbColor: colorScheme.outline,
                    inactiveTrackColor: colorScheme.surfaceContainerHighest,
                    onChanged: (_) => ThemeController.toggleTheme(),
                  );
                },
              ),
            ),

            Divider(color: colorScheme.outlineVariant, height: 32),

            // ── Log Out ───────────────────────────────────────────────────
            _buildListTile(
              context: context,
              icon: Icons.logout_rounded,
              title: 'Log Out',
              onTap: () async {
                final userProvider = context.read<UserProvider>();
                final nav = Navigator.of(context);
                await userProvider.logout();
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
      leading: Icon(icon, color: colorScheme.onSurface, size: 26),
      title: Text(
        title,
        style: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.none,
        ),
      ),
      trailing: trailing ??
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
    );
  }

  Future<File> _saveImageToAppDir(XFile image) async {
    final appDir = await getApplicationDocumentsDirectory();
    const fileName = 'profile_picture.png';
    return File(image.path).copy('${appDir.path}/$fileName');
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final userProvider = context.read<UserProvider>();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      final savedImage = await _saveImageToAppDir(image);
      await userProvider.updateProfileImage(savedImage);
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
