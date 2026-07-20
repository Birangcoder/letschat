import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/messageModel.dart';
import '../../data/repository/messageRepository.dart';

final messageRepositoryProvider = Provider<MessageRepository>((ref) {
  return MessageRepository();
});

final messageProvider = StreamProvider.family<List<ChatMessage>, String>((ref, chatId) {
  final repository = ref.watch(messageRepositoryProvider);
  return repository.messageStream(chatId);
});
