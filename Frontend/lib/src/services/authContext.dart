import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  int? _userId;
  String? _userName;
  String? _email;
  String? _rol;
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;
  String? get userName => _userName;
  int? get userId => _userId;
  String? get rol => _rol;
  String? get email => _email;

  void login(int id, String name, String email, String rol) {
    _userId = id;
    _userName = name;
    _email = email;
    _rol = rol;
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _userId = null;
    _userName = null;
    _email = null;
    _rol = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}
