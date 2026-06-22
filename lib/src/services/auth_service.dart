import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
class AuthService {
  static final AuthService instance = AuthService._internal();
  factory AuthService() => instance;
  AuthService._internal();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  Future<firebase_auth.UserCredential?> signInWithFacebook() async {
    try {
      final fbProvider = firebase_auth.FacebookAuthProvider();
      final result = await firebase_auth.FirebaseAuth.instance.signInWithPopup(fbProvider);
      if (result.user != null) {
        await _saveUserLocally(
          id: result.user!.uid,
          displayName: result.user!.displayName ?? '',
          email: result.user!.email ?? '',
          photoUrl: result.user!.photoURL ?? '',
        );
      }
      return result;
    } catch (e) {
      return null;
    }
  }

  Future<GoogleSignInAccount?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account != null) {
        await _saveUserLocally(
          id: account.id,
          displayName: account.displayName ?? '',
          email: account.email,
          photoUrl: account.photoUrl ?? '',
        );
      }
      return account;
    } catch (error) {
      return null;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    try {
      await firebase_auth.FirebaseAuth.instance.signOut();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.setBool('is_logged_in', false);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_logged_in') ?? false;
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? userData = prefs.getString('user_data');
    if (userData != null) {
      return jsonDecode(userData);
    }
    return null;
  }

  Future<void> _saveUserLocally({required String id, required String displayName, required String email, required String photoUrl}) async {
    final prefs = await SharedPreferences.getInstance();
    final userData = {
      'id': id,
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
    };
    await prefs.setString('user_data', jsonEncode(userData));
    await prefs.setBool('is_logged_in', true);
  }

  Future<String?> getUserId() async {
    final user = await getCurrentUser();
    return user?['id'];
  }
}
