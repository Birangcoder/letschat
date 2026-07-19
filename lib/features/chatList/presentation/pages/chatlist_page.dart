import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:letschat/core/constants/AppRouteName.dart';

import '../provider/chatProvider.dart';

class ChatList extends ConsumerWidget {
  const ChatList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // print(FirebaseAuth.instance.currentUser?.uid);
    final chatAsync = ref.watch(chatProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Chat list')),
      body: Column(
        children: [
          Expanded(
            child: chatAsync.when(
              data: (chats) {
                return ListView.builder(
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final chat = chats[index];
                    return ListTile(
                      title: Text(chat.lastMessage),
                      onTap: () => context.pushNamed(
                        AppRouteName.message,
                        pathParameters: {'chatId': chat.id},
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) {
                debugPrint('Chat stream error: $err');
                debugPrint('$stack');
                return Center(child: Text('Error: $err'));
              },
            ),
          ),
        ],
      ),
    );
  }
}
