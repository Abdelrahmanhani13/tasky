import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tasky/core/constants/storage_key.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/core/theme/theme_controller.dart';
import 'package:tasky/features/profile/user_details_screen.dart';
import 'package:tasky/features/welcome/welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = '';
  String motivationQuote = '';
  bool isLoading = true;
  File? _selectedImage;
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = PrefsService().getString(StorageKey.userName) ?? '';
    final quote = PrefsService().getString(StorageKey.motivationQuote) ?? '';
    final imagePath = PrefsService().getString(StorageKey.profileImagePath);

    if (!mounted) return;

    setState(() {
      userName = name;
      motivationQuote = quote;
      if (imagePath != null && File(imagePath).existsSync()) {
        _selectedImage = File(imagePath);
      }
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  // Profile picture + edit button
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 65,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        backgroundImage: _selectedImage == null
                            ? AssetImage('assets/images/Thumbnail.png')
                            : FileImage(_selectedImage!),
                      ),
                      GestureDetector(
                        onTap: _showImageSourceDialog,
                        child: Container(
                          height: 36,
                          width: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context)
                                .colorScheme
                                .primaryContainer, // green in light, adapts in dark
                          ),
                          child: Icon(
                            Icons.camera_alt_rounded,
                            color: Color(0xff15B86C),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Name
                  Text(
                    userName.isEmpty ? 'User' : userName,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.none,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Motivation quote
                  Text(
                    motivationQuote.isEmpty ? 'Keep going!' : motivationQuote,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Section title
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

                  // List items
                  _buildListTile(
                    icon: Icons.person_rounded,
                    title: 'User Details',
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UserDetailsScreen(
                            userName: userName,
                            motivationQuote: motivationQuote,
                          ),
                        ),
                      );
                      if (result == true && mounted) {
                        _loadUserData();
                      }
                    },
                  ),

                  Divider(color: colorScheme.outlineVariant, height: 32),

                  _buildListTile(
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
                          inactiveTrackColor:
                              colorScheme.surfaceContainerHighest,
                          onChanged: (value) {
                            ThemeController.toggleTheme();
                          },
                        );
                      },
                    ),
                  ),

                  Divider(color: colorScheme.outlineVariant, height: 32),

                  _buildListTile(
                    icon: Icons.logout_rounded,
                    title: 'Log Out',
                    onTap: () async {
                      await PrefsService().remove(StorageKey.userName);
                      await PrefsService().remove(StorageKey.motivationQuote);
                      await PrefsService().remove(StorageKey.tasks);

                      if (mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => WelcomeScreen()),
                          (_) => false,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildListTile({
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
      trailing:
          trailing ??
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
    );
  }

  Future<File> _saveImageToAppDir(XFile image) async {
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = 'profile_picture.png';
    final savedImage = await File(image.path).copy('${appDir.path}/$fileName');
    return savedImage;
  }

  // Future<void> _pickImage(ImageSource source) async {
  //   final ImagePicker picker = ImagePicker();

  //   final XFile? image = await picker.pickImage(source: source);

  //   if (image != null) {
  //     setState(() {
  //       _selectedImage = File(image.path);
  //     });
  //   }
  // }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      final savedImage = await _saveImageToAppDir(image);

      // خزن المسار في SharedPreferences
      await PrefsService().setString(
        StorageKey.profileImagePath,
        savedImage.path,
      );

      setState(() {
        _selectedImage = savedImage;
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
