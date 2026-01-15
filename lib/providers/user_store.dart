import 'dart:io';
import 'package:flutter/material.dart';
import 'package:loginandcamera/models/user_model.dart';

class UserStore extends ChangeNotifier {
  UserModel? _user;
  File? _capturedImage;

  UserModel? get user => _user;
  File? get capturedImage => _capturedImage;

  void setUser(UserModel user) {
    _user = user;
    _capturedImage = null;
    notifyListeners();
  }

  void setCapturedImage(String path){
    _capturedImage = File(path);
    notifyListeners();
  }

}