import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  /// REGISTER (par défaut = student)
  Future<void> register({
    required String email,
    required String password,
    String role = 'student',
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user!.uid;

    // 🔥 CRÉATION DU DOCUMENT FIRESTORE
    await _db.collection('users').doc(uid).set({
      'email': email,
      'role': role, // student par défaut
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// LOGIN
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}
