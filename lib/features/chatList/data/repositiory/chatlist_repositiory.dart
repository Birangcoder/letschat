import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:letschat/features/chatList/data/model/chatListModel.dart';

class ChatlistRepositiory {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Stream<List<ChatListModel>> chatListStream(){
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: FirebaseAuth.instance.currentUser?.uid)
        .orderBy('sendTime')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ChatListModel.fromFirebase(doc)).toList());
  }
}