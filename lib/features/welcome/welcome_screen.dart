import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _globalKey,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset('assets/images/logo.svg'),
                      SizedBox(width: AppSizes.logoTextGap),
                      Text(
                        'Tasky',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                    ],
                  ),

                  SizedBox(height: AppSizes.h108),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Welcome To Tasky ',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      SizedBox(width: AppSizes.welcomeTextGap),
                      SvgPicture.asset('assets/images/wave_hand.svg'),
                    ],
                  ),
                  SizedBox(height: AppSizes.h8),
                  Text(
                    'Your productivity journey starts here.',
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall!
                        .copyWith(fontSize: AppSizes.subtitleFont),
                  ),
                  SizedBox(height: AppSizes.h24),
                  SvgPicture.asset(
                    'assets/images/pana.svg',
                    width: AppSizes.panaWidth,
                    height: AppSizes.panaHeight,
                  ),
                  SizedBox(height: AppSizes.h28),

                  // Full Name Label
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Full Name',
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall!
                            .copyWith(fontSize: AppSizes.subtitleFont),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSizes.h8),

                  // TextFormField
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                    child: TextFormField(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'field must be not empty';
                        }
                        return null;
                      },
                      controller: controller,
                      style: TextStyle(color: const Color(0xffFFFCFC), fontSize: AppSizes.fs16),
                      cursorColor: Colors.white,
                      decoration: InputDecoration(
                        hintText: 'e.g. Sarah Khalid',
                        hintStyle: TextStyle(fontSize: AppSizes.fs16),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSizes.h24),

                  // Button
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.r100),
                        ),
                        backgroundColor: const Color(0xff15B86C),
                        foregroundColor: const Color(0xffFFFCFC),
                        fixedSize: Size.fromHeight(AppSizes.buttonHeight),
                      ),
                      onPressed: () async {
                        if (_globalKey.currentState!.validate()) {
                          await PrefsService().setString(
                            StorageKey.userName,
                            controller.text,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MainScreen(),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.error_outline, color: Colors.white),
                                  SizedBox(width: AppSizes.snackbarIconGap),
                                  Text(
                                    "Login failed, please try again",
                                    style: TextStyle(fontSize: AppSizes.fs14),
                                  ),
                                ],
                              ),
                              backgroundColor: const Color(0xff3A3A3A),
                              behavior: SnackBarBehavior.floating,
                              margin: EdgeInsets.symmetric(
                                horizontal: AppSizes.snackbarHorizontalMargin,
                                vertical: AppSizes.snackbarVerticalMargin,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppSizes.r12),
                              ),
                              elevation: 6,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: Text("Let’s Get Started", style: TextStyle(fontSize: AppSizes.fs16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}