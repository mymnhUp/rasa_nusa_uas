import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/auth_controller.dart';
import 'controllers/recipe_controller.dart';
import 'controllers/review_controller.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authController = AuthController();
  await authController.initialize();

  Get.put<AuthController>(authController);
  Get.put(RecipeController());
  Get.put(ReviewController());

  runApp(const RasaNusaApp());
}

class RasaNusaApp extends StatelessWidget {
  const RasaNusaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RasaNusa',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF68452C),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF7F0),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Obx(() {
      if (auth.isLoggedIn.value) {
        return HomePage();
      }
      return const LoginPage();
    });
  }
}
