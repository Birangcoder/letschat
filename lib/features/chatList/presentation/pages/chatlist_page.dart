import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:letschat/core/constants/AppRouteName.dart';

import '../../../authentication/presentation/controller/auth_controller.dart';
import '../../../authentication/presentation/provider/auth_providers.dart';
import '../../../profile/presentation/provider/user_providers.dart';
import '../provider/chatProvider.dart';

class ChatList extends ConsumerWidget {
  const ChatList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    print(FirebaseAuth.instance.currentUser?.uid);
    final currentUser = FirebaseAuth.instance.currentUser!;
    final chatsAsync = ref.watch(chatProvider);
    final myUid = ref.watch(currentUserProvider)?.uid;
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat list'),
        actions: [
          Text(currentUser.displayName ?? 'User'),
          SizedBox(width: 10,),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: chatsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          Center(child: Text('Error: $e'));
          print(e);
          return null;
        },
        data: (snapshot) {
          // final docs = snapshot.docs;
          if (snapshot.isEmpty) {
            return const Center(child: Text('No chats yet'));
          }

          return ListView.separated(
            itemCount: snapshot.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
            itemBuilder: (context, index) {
              final chat = snapshot[index];
              // final data = chat.data();
              final participants = List<String>.from(chat.participants);
              final otherUid = participants.firstWhere(
                (id) => id != myUid,
                orElse: () => '',
              );
              final isGroup = chat.isGroup ?? false;
              final lastMessage = chat.lastMessage ?? '';

              if (isGroup) {
                return _ChatTile(
                  title: chat.groupName ?? 'Group',
                  subtitle: lastMessage,
                  onTap: () => context.pushNamed(
                    AppRouteName.message,
                    pathParameters: {'chatId': chat.id},
                    extra: {'user': chat.groupName, 'type': "group"},
                  ),
                );
              }

              // 1-on-1 chat: resolve the other participant's username
              final otherUserAsync = ref.watch(userProvider(otherUid));
              return otherUserAsync.when(
                loading: () => const _ChatTileSkeleton(),
                error: (_, __) => _ChatTile(
                  title: 'Unknown user',
                  subtitle: lastMessage,
                  onTap: () => context.pushNamed(
                    AppRouteName.message,
                    pathParameters: {'chatId': chat.id},
                    extra: {'user': 'Unknown user', 'type': "single"},
                  ),
                ),
                data: (user) => _ChatTile(
                  title: user?.username ?? 'Unknown user',
                  subtitle: lastMessage,
                  onTap: () => context.pushNamed(
                    AppRouteName.message,
                    pathParameters: {'chatId': chat.id},
                    extra: {'user': user?.username ?? 'Unknown user', 'type': "single"},
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          FloatingActionButton(
            child: Icon(Icons.person_add),
            onPressed: () => context.pushNamed(AppRouteName.users),
          ),
          FloatingActionButton(
            child: Icon(Icons.group_add),
            onPressed: () => context.pushNamed(AppRouteName.createGroup),
          ),
        ],
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ChatTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: Colors.blueGrey.shade100,
        child: Text(
          title.isNotEmpty ? title[0].toUpperCase() : '?',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Colors.grey.shade600),
      ),
    );
  }
}

class _ChatTileSkeleton extends StatelessWidget {
  const _ChatTileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      leading: CircleAvatar(backgroundColor: Colors.black12),
      title: SizedBox(height: 12, child: ColoredBox(color: Colors.black12)),
    );
  }
}
