import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/user_store.dart';

class PreviewScreen extends StatelessWidget {
  final String imagePath;
  const PreviewScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: FileImage(File(imagePath)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 40),

            const Text(
              "Scan your face sucess",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Colors.lightGreen,
              ),
            ),

            SizedBox(height: 40),
            SizedBox(
              width: 200,
              height: 50,
              child: FilledButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  final userId = prefs.getString('saved_user_id');


                  if (userId != null) {
                    final directory = await getApplicationDocumentsDirectory();

                    final permanentPath =
                        '${directory.path}/profile_$userId.jpg';

                    final originalFile = File(imagePath);

                    await originalFile.copy(permanentPath);


                    context.read<UserStore>().setCapturedImage(permanentPath);

                    await prefs.setString(
                      'saved_image_path_$userId',
                      permanentPath,
                    );

              
                  }

                  Navigator.pop(context, true);
                },
                child: Text("back to main"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
