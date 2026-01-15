import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:loginandcamera/models/user_model.dart';
import 'package:loginandcamera/providers/user_store.dart';
import 'package:loginandcamera/screens/home.dart';
import 'package:loginandcamera/screens/login.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    cameras = await availableCameras();
  } catch (err) {
    print("Error: ไม่พบกล้อง ($err)");
  }

  final prefs = await SharedPreferences.getInstance();
  final savedUserData = prefs.getString('user_data');
  final savedUserId = prefs.getString('saved_user_id');
  final savedImagePath = savedUserId != null
      ? prefs.getString('saved_image_path_$savedUserId')
      : null;

  runApp(
    ChangeNotifierProvider(
      create: (context) {
        final store = UserStore();

        if (savedUserData != null) {
          final json = jsonDecode(savedUserData);
          store.setUser(UserModel.fromJson(json));
        }

        if (savedImagePath != null && File(savedImagePath).existsSync()) {
          store.setCapturedImage(savedImagePath);
        }

        return store;
      },
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final userStore = context.watch<UserStore>();

    return MaterialApp(
      home: userStore.user != null ? const HomeScreen() : const LoginScreen(),
    );
  }
}
