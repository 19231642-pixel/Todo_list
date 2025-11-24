import 'package:flutter/foundation.dart';

/// Controller login dummy (in-memory).
class AuthController extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  Future<bool> login({required String username, required String password}) async {
    // Simulasi proses auth sederhana.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (username == 'user' && password == '123456') {
      _isLoggedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }
}
