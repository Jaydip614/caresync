import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of user changes
  Stream<UserModel?> get user {
    return _auth.authStateChanges().asyncMap((User? user) async {
      if (user == null) return null;
      
      // Fetch user role and details from Firestore
      DocumentSnapshot doc = await _db.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, user.uid);
      }
      // Fallback if user exists in Auth but not Firestore (shouldn't happen ideally)
      return UserModel(uid: user.uid, email: user.email!, role: 'patient');
    });
  }

  // Sign in
  Future<UserModel?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      User? user = result.user;
      if (user != null) {
        DocumentSnapshot doc = await _db.collection('users').doc(user.uid).get();
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, user.uid);
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // Register
  Future<UserModel?> register(String email, String password, String role, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      User? user = result.user;
      if (user != null) {
        // Create user document in Firestore
        await _db.collection('users').doc(user.uid).set({
          'email': email,
          'role': role,
          'name': name,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return UserModel(uid: user.uid, email: email, role: role, name: name);
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
