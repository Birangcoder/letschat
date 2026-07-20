import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/messageModel.dart';

class MessageRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ChatMessage>> messageStream(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('message')
        .orderBy('time', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatMessage.fromFirebase(doc))
              .toList(),
        );
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String message,
  }) async {
    final chatRef = _firestore.collection('chats').doc(chatId);

    await chatRef.collection('message').add({
      'senderId': senderId,
      'senderName': senderName,
      'message': message,
      'time': FieldValue.serverTimestamp(),
    });

    await chatRef.update({
      'lastMessage': message,
      'sendTime': FieldValue.serverTimestamp(),
    });
  }
}
