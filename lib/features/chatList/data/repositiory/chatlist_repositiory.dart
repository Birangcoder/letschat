// chatListRepository.dart (your existing file)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:letschat/features/chatList/data/model/chatListModel.dart';

class ChatlistRepositiory {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ChatListModel>> chatListStream() {
    return _firestore
        .collection('chats')
        .where(
          'participants',
          arrayContains: FirebaseAuth.instance.currentUser?.uid,
        )
        .orderBy('sendTime', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatListModel.fromFirebase(doc))
              .where(
                (chat) =>
                    chat.isGroup == true ||
                    (chat.lastMessage.isEmpty == false &&
                        chat.lastMessage!.isNotEmpty),
              )
              .toList(),
        );
  }

  Future<String> createGroupChat({
    required String groupName,
    required List<String> memberUids,
    String groupImage = '',
  }) async {
    final myUid = FirebaseAuth.instance.currentUser!.uid;

    // Make sure the creator is always included, and avoid duplicate uids
    final participants = {myUid, ...memberUids}.toList();

    final newChatRef = await _firestore.collection('chats').add({
      'participants': participants,
      'isGroup': true,
      'groupName': groupName,
      'groupImage': groupImage,
      'lastMessage': '',
      'sendTime': FieldValue.serverTimestamp(),
      'createdBy': myUid,
    });

    return newChatRef.id;
  }

  /// Returns existing chatId if a 1-on-1 chat already exists between
  /// the current user and [otherUid], otherwise creates a new one.
  Future<String> getOrCreateChat(String otherUid) async {
    final myUid = FirebaseAuth.instance.currentUser!.uid;

    final query = await _firestore
        .collection('chats')
        .where('participants', arrayContains: myUid)
        .where('isGroup', isEqualTo: false)
        .get();

    for (final doc in query.docs) {
      final participants = List<String>.from(doc['participants']);
      if (participants.contains(otherUid)) {
        return doc.id; // existing chat found
      }
    }

    final newChatRef = await _firestore.collection('chats').add({
      'participants': [myUid, otherUid],
      'isGroup': false,
      'groupName': '',
      'groupImage': '',
      'lastMessage': '',
      'sendTime': FieldValue.serverTimestamp(),
    });

    return newChatRef.id;
  }
}
