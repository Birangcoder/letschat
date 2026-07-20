import 'package:cloud_firestore/cloud_firestore.dart';

class ChatListModel {
  final String id;
  final String lastMessage;
  final String groupName;
  final String groupImage;
  final bool isGroup;
  final DateTime sendTime;
  final List<String> participants;

  const ChatListModel({
    required this.id,
    required this.lastMessage,
    required this.groupName,
    required this.groupImage,
    required this.isGroup,
    required this.participants,
    required this.sendTime,
  });

  factory ChatListModel.fromFirebase(DocumentSnapshot doc){
    final data = doc.data() as Map<String, dynamic>;
    return ChatListModel(id: doc.id,
      lastMessage: data['lastMessage'] ?? '',
      groupName: data['groupName'] ?? '',
      groupImage: data['groupImage'] ?? '',
      isGroup: data['isGroup'] ?? false,
      participants: List<String>.from(data['participants'] ?? []),
      sendTime: (data['sendTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
