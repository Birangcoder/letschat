import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/chatListModel.dart';
import '../../data/repositiory/chatlist_repositiory.dart';

final chatRepositoryProvider = Provider<ChatlistRepositiory>((ref) {
  return ChatlistRepositiory();
});

final chatProvider = StreamProvider<List<ChatListModel>>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.chatListStream();
});

// chatListProvider.dart
final chatlistRepositoryProvider = Provider((ref) => ChatlistRepositiory());