import 'dart:io';

import 'package:flutter/material.dart';
import 'package:loginandcamera/providers/user_store.dart';
import 'package:loginandcamera/screens/camera.dart';
import 'package:loginandcamera/screens/login.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreen();
}

class _HomeScreen extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final userStore = context.watch<UserStore>();
    final user = userStore.user;
    final capturedImage = userStore.capturedImage;
    return Scaffold(
      backgroundColor: Colors.white,

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 60, 20, 0),
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.black),
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();

                    final allKeys = prefs.getKeys();
                    final imagePaths = <String, String>{};

                    for (var key in allKeys) {
                      if (key.startsWith('saved_image_path_')) {
                        final value = prefs.getString(key);
                        if (value != null) {
                          imagePaths[key] = value;
                        }
                      }
                    }

                    await prefs.remove('saved_user_id');
                    await prefs.remove('user_data');

                    for (var entry in imagePaths.entries) {
                      await prefs.setString(entry.key, entry.value);
                    }

                    if (context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (c) => LoginScreen()),
                      );
                    }
                  },
                  child: const Text("Logout"),
                ),
              ),
            ],
          ),
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 50),
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey,
                border: Border.all(color: Colors.white, width: 4),
                image: capturedImage != null
                    ? DecorationImage(
                        image: FileImage(capturedImage),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 20),

          if (user != null)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 50),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Username: ${user.username}",
                          style: const TextStyle(fontSize: 18),
                        ),
                        Text(
                          "Email: ${user.email}",
                          style: const TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

          const SizedBox(height: 100),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: Size(300, 40),
                  backgroundColor: Colors.black,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CameraScreen()),
                  );
                },
                child: Text("Scan Your Face"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
