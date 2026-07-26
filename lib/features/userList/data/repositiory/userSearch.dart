import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../profile/presentation/provider/user_providers.dart';

final allUsersProvider = StreamProvider.family<QuerySnapshot<Map<String, dynamic>>, String>((ref, search) {
  final firestore = ref.watch(firestoreProvider);
  if (search.isEmpty) {
    return firestore.collection('users').snapshots();
  }

  return firestore
      .collection('users')
      .orderBy('username')
      .startAt([search])
      .endAt(['$search\uf8ff'])
      .snapshots();
});

final groupParticipantsProvider =
StreamProvider.family<List<String>, String>((ref, chatId) {
  final firestore = ref.watch(firestoreProvider);
  return firestore.collection('chats').doc(chatId).snapshots().map((doc) {
    final data = doc.data();
    if (data == null) return <String>[];
    return List<String>.from(data['participants'] ?? []);
  });
});

// Somewhere in your providers file
final searchQueryProvider = StateProvider<String>((ref) => '');