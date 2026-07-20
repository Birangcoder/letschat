// user_providers.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/user_model.dart';

final firestoreProvider = Provider((ref) => FirebaseFirestore.instance);

// Fetch a single user's profile by uid — cached per uid automatically by Riverpod
final userProvider = StreamProvider.family<AppUser?, String>((ref, uid) {
  final firestore = ref.watch(firestoreProvider);
  return firestore.collection('users').doc(uid).snapshots().map((doc) {
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data()!);
  });
});