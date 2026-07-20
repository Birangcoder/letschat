import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../profile/presentation/provider/user_providers.dart';
import '../provider/auth_providers.dart';

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._auth, this._firestore) : super(const AsyncData(null));

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    });
  }

  Future<void> signUp(String email, String password, String username) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user!.uid;

      await credential.user!.updateDisplayName(username);

      await _firestore.collection('users').doc(uid).set({
        'username': username,
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> sendPasswordReset(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _auth.sendPasswordResetEmail(email: email.trim());
    });
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
      return AuthController(
        ref.watch(firebaseAuthProvider),
        ref.watch(firestoreProvider),
      );
    });
