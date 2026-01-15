import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> authChanges() => _auth.authStateChanges();

  Future<UserCredential> signInWithEmail(String email, String password) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> signUpWithEmail(String email, String password) async {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // ✅ Alias para que tu LoginScreen no falle
  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) {
    return signInWithEmail(email, password);
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) {
    return signUpWithEmail(email, password);
  }

  Future<void> signOut() async => _auth.signOut();
}
