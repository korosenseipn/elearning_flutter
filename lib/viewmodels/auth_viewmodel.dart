import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';


class AuthViewModel extends ChangeNotifier {
  final AuthService _service = AuthService();

  bool isLoading = false;
  String? errorMessage;

  User? get user => _service.currentUser;

  // ✅ AJOUT OBLIGATOIRE
  bool get isLoggedIn => user != null;

  /// REGISTER
  Future<bool> register(
    String email,
    String password, {
    String role = 'student',
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _service.register(
        email: email,
        password: password,
        role: role,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message;
      return false;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// LOGIN
  Future<bool> login(String email, String password) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _service.login(
        email: email,
        password: password,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message;
      return false;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// LOGOUT
  Future<void> logout() async {
    await _service.logout();
    notifyListeners();
  }
}
