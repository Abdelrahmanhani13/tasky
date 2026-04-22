import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasky/core/constants/app_sizes.dart';        // ← new import
import 'package:tasky/core/constants/storage_key.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/features/navigation/main_screen.dart';

class WelcomeScreen extends StatelessWidget {
  WelcomeScreen({super.key});

  final TextEditingController controller = TextEditingController();
  final GlobalKey<FormState> _globalKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          // ── Background Design (Static) ──────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.45,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xff15B86C),
                    Color(0xFF006C4F),
                  ],
                ),
              ),
              child: Opacity(
                opacity: 0.1,
                child: Padding(
                  padding: EdgeInsets.only(top: AppSizes.h108),
                  child: SvgPicture.asset(
                    'assets/images/logo.svg',
                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                    width: 200.w,
                  ),
                ),
              ),
            ),
          ),

          // ── Main Content ───────────────────────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.p24),
              child: Form(
                key: _globalKey,
                child: Column(
                  children: [
                    SizedBox(height: AppSizes.h24),
                    // Header Logo
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/images/logo.svg',
                          height: 32.h,
                          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                        ),
                        SizedBox(width: AppSizes.w8),
                        Text(
                          'Tasky',
                          style: textTheme.displayMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: AppSizes.h40),
                    // Illustration
                    SvgPicture.asset(
                      'assets/images/pana.svg',
                      width: AppSizes.panaWidth,
                      height: 280.h,
                    ),

                    SizedBox(height: AppSizes.h24),
                    // Form Container (Glass-like or solid surface)
                    Container(
                      padding: EdgeInsets.all(AppSizes.p24),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.light 
                            ? Colors.white 
                            : colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppSizes.r24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome Back!',
                            style: textTheme.displaySmall?.copyWith(
                              fontSize: AppSizes.fs24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: AppSizes.h8),
                          Text(
                            'Stay organized and boost your productivity.',
                            style: textTheme.titleSmall,
                          ),
                          
                          SizedBox(height: AppSizes.h32),
                          
                          Text(
                            'Full Name',
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: AppSizes.h8),
                          TextFormField(
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your name';
                              }
                              return null;
                            },
                            controller: controller,
                            style: textTheme.bodyLarge,
                            decoration: InputDecoration(
                              hintText: 'e.g. Sarah Khalid',
                              prefixIcon: const Icon(Icons.person_outline_rounded),
                              fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                            ),
                          ),

                          SizedBox(height: AppSizes.h32),

                          // Button
                          Container(
                            width: double.infinity,
                            height: AppSizes.buttonHeight,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppSizes.r12),
                              gradient: const LinearGradient(
                                colors: [Color(0xff15B86C), Color(0xFF00965A)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xff15B86C).withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppSizes.r12),
                                ),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () async {
                                if (_globalKey.currentState!.validate()) {
                                  final nav = Navigator.of(context);
                                  await PrefsService().setString(
                                    StorageKey.userName,
                                    controller.text,
                                  );
                                  nav.push(
                                    MaterialPageRoute(builder: (_) => const MainScreen()),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text("Success is just a name away!"),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(AppSizes.r12),
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                "Let’s Get Started",
                                style: TextStyle(
                                  fontSize: AppSizes.fs16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}