import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:loginandcamera/models/user_model.dart';
import 'package:loginandcamera/providers/user_store.dart';
import 'package:loginandcamera/screens/home.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();

  bool _isLoading = false;

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final id = _idController.text;

      try {
        final url = Uri.parse('https://jsonplaceholder.typicode.com/users/$id');
        print("กำลังยิงไปที่: $url");

        final response = await http.get(
          url,
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        );

        print("Status Code: ${response.statusCode}");
        print("Response Body: ${response.body}");

        if (!mounted) return;

        if (response.statusCode == 200) {
          final json = jsonDecode(response.body);
          final user = UserModel.fromJson(json);

          if (mounted) {
            context.read<UserStore>().setUser(user);
          }

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('saved_user_id', id);
          await prefs.setString('user_data', jsonEncode(json));

          final savedImagePath = prefs.getString('saved_image_path_$id');

          if (savedImagePath != null && File(savedImagePath).existsSync()) {
            if (mounted) {
              context.read<UserStore>().setCapturedImage(savedImagePath);
            }
          }

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("ไม่พบ ID: $id")));
          }
        }
      } catch (err) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("เกิดข้อผิดพลาด: $err")));
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(50),
        child: Container(
          margin: EdgeInsets.only(top: 200),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _idController,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "กรุณาใส่ตัวเลข";
                    }
                    int? num = int.tryParse(value);
                    if (num == null || num < 1 || num > 10) {
                      return "ต้องเป็นเลข 1-10 เท่านั้น";
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: "ใส่เลข 1-10",
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black, width: 1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black, width: 1.5),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 1.5),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 1.5),
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                FilledButton(
                  onPressed: _handleLogin,
                  style: FilledButton.styleFrom(minimumSize: Size(500, 50)),
                  child: Text("Login"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
