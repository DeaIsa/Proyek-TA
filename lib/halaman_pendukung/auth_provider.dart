import 'package:flutter/material.dart';
import 'auth_services.dart';

class AuthProvider extends ChangeNotifier {

  final AuthService _service =
      AuthService();

  bool isLoading = false;

  // LOGIN
  Future<void> login({

    required String email,
    required String password,

  }) async {

    isLoading = true;
    notifyListeners();

    try {

      await _service.login(

        email: email,
        password: password,
      );

    } catch (e) {

      debugPrint(
        e.toString(),
      );
    }

    isLoading = false;
    notifyListeners();
  }

  // REGISTER
  Future<void> register({

    required String email,
    required String password,

  }) async {

    isLoading = true;
    notifyListeners();

    try {

      await _service.register(

        email: email,
        password: password,
      );

    } catch (e) {

      debugPrint(
        e.toString(),
      );
    }

    isLoading = false;
    notifyListeners();
  }

  // LOGOUT
  Future<void> logout() async {

    await _service.logout();

    notifyListeners();
  }
}