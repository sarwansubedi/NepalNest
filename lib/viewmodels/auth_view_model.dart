import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthViewModel {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ================= SIGN UP =================
  Future<String> signup(
    String name,
    String email,
    String password,
    String phone,
    String address,
  ) async {

    try {

      // Create Firebase Auth user
      UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user;

      if (user == null) return "SignUp Failed";

      // Send email verification
      await user.sendEmailVerification();

      // Save user data in Firestore
      await _firestore.collection("users").doc(user.uid).set({

        "uid": user.uid,

        "name": name.trim(),

        "email": email.trim(),

        "phone": phone.trim(),        // NEW FIELD

        "address": address.trim(),    // NEW FIELD

        "createdAt": FieldValue.serverTimestamp(),

      });

      return "SignUp Successful. Please verify your email.";

    } on FirebaseAuthException catch (e) {

      return e.message ?? "SignUp Failed";

    } catch (e) {

      return "Error: $e";

    }
  }


  // ================= LOGIN =================
  Future<String> login(String email, String password) async {

    try {

      UserCredential credential =
          await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user;

      if (user == null) return "Login Failed";

      if (!user.emailVerified) {

        await _auth.signOut();

        return "Please verify your email before login.";

      }

      return "Login Successful";

    } on FirebaseAuthException catch (e) {

      return e.message ?? "Login Failed";

    }
  }


  // ================= FORGOT PASSWORD =================
  Future<String> resetPassword(String email) async {

    try {

      await _auth.sendPasswordResetEmail(
        email: email.trim(),
      );

      return "Password reset email sent. Check your inbox.";

    } on FirebaseAuthException catch (e) {

      return e.message ?? "Failed to send reset email";

    }
  }


  // ================= LOGOUT =================
  Future<void> logout() async {

    await _auth.signOut();

  }

}
