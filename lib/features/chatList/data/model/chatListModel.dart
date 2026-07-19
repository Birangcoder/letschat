import 'package:cloud_firestore/cloud_firestore.dart';

class ChatListModel {
  final String id;
  final String lastMessage;
  final DateTime sendTime;
  final List<String> participants;

  const ChatListModel({
    required this.id,
    required this.lastMessage,
    required this.participants,
    required this.sendTime,
  });

  factory ChatListModel.fromFirebase(DocumentSnapshot doc){
    final data = doc.data() as Map<String, dynamic>;
    return ChatListModel(id: doc.id,
      lastMessage: data['lastMessage'] ?? '',
      participants: List<String>.from(data['participants'] ?? []),
      sendTime: (data['sendTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
