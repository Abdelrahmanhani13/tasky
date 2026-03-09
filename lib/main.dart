import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/core/theme/dark_theme.dart';
import 'package:tasky/core/theme/light_theme.dart';
import 'package:tasky/core/theme/theme_controller.dart';
import 'package:tasky/features/navigation/main_screen.dart';
import 'package:tasky/features/welcome/welcome_screen.dart';
import 'package:tasky/providers/task_provider.dart';
import 'package:tasky/providers/user_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await PrefsService().init();
  ThemeController().init();
  final userName = PrefsService().getString('username');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()..loadTasks()),
        ChangeNotifierProvider(create: (_) => UserProvider()..loadUser()),
      ],
      child: MyApp(userName: userName),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.userName});

  final String? userName;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeController.themeNotifier,
      builder: (BuildContext context, value, Widget? child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Tasky App',
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: value,
        home: userName == null ? WelcomeScreen() : MainScreen(),
      ),
    );
  }
}
