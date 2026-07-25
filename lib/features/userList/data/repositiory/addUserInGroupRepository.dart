import 'package:cloud_firestore/cloud_firestore.dart';

class AddUserInGroupRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addUserInGroup({
    required List<String> uId,
    required String chatId,
  }) async {
    final chatRef = _firestore.collection('chats').doc(chatId);
    await chatRef.update({
      'participants': FieldValue.arrayUnion(uId),
    });
  }
}
