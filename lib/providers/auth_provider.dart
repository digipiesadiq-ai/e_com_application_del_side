import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

enum AuthRoute { newPartner, existingPartner, pendingPartner }

class DpAuthProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _googleSignIn = GoogleSignIn();

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // REPLACE _getRoute() with:
  Future<AuthRoute?> _getRoute(String uid) async {
    final doc = await _firestore.collection('delivery_partners').doc(uid).get();
    if (!doc.exists) return AuthRoute.newPartner;

    final status = doc.data()?['registrationStatus'] ?? 'pending';
    if (status == 'approved') return AuthRoute.existingPartner;
    return AuthRoute.pendingPartner; // new route
  }

  // // ─── Check if partner doc exists ────────────────
  // Future<AuthRoute> _getRoute(String uid) async {
  //   final doc = await _firestore.collection('delivery_partners').doc(uid).get();
  //   return doc.exists ? AuthRoute.existingPartner : AuthRoute.newPartner;
  // }

  // ─── Email Login ─────────────────────────────────
  Future<AuthRoute?> loginWithEmail(String email, String password) async {
    _setLoading(true);
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final route = await _getRoute(result.user!.uid);
      _setLoading(false);
      return route;
    } on FirebaseAuthException catch (e) {
      _error = _friendlyError(e.code);
      _setLoading(false);
      return null;
    }
  }

  // ─── Email Register ───────────────────────────────
  Future<AuthRoute?> registerWithEmail(String email, String password) async {
    _setLoading(true);
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      _setLoading(false);
      return AuthRoute.newPartner; // always new
    } on FirebaseAuthException catch (e) {
      _error = _friendlyError(e.code);
      _setLoading(false);
      return null;
    }
  }

  // ─── Google Sign-In ───────────────────────────────
  Future<AuthRoute?> signInWithGoogle() async {
    _setLoading(true);
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _setLoading(false);
        return null; // user cancelled
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final result = await _auth.signInWithCredential(credential);
      final route = await _getRoute(result.user!.uid);
      _setLoading(false);
      return route;
    } catch (e) {
      _error = 'Google sign-in failed. Try again.';
      _setLoading(false);
      return null;
    }
  }

  // ─── Forgot password ──────────────────────────────
  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    try {
      await _auth.sendPasswordResetEmail(email: email);
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Could not send reset email.';
      _setLoading(false);
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    if (val) _error = null;
    notifyListeners();
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'Email already registered. Try logging in.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      default:
        return 'Something went wrong. Try again.';
    }
  }
}
