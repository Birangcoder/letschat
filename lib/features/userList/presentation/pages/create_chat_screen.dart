// users_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/AppRouteName.dart';
import '../../../authentication/presentation/provider/auth_providers.dart';
import '../../../chatList/presentation/provider/chatProvider.dart';
import '../../data/repositiory/userSearch.dart';

class CreateChatScreen extends ConsumerWidget {
  const CreateChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(searchQueryProvider);
    final usersAsync = ref.watch(allUsersProvider(searchQuery));
    final myUid = ref.watch(currentUserProvider)?.uid;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: InputDecoration(
            hintText: "Search user...",
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(40),
              borderSide: BorderSide.none,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(40),
              borderSide: const BorderSide(color: Color(0xFF6F6F70), width: 2),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(40),
              borderSide: const BorderSide(color: Color(0xFF00A2E8), width: 2),
            ),

            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (value) {
            ref.read(searchQueryProvider.notifier).state = value;
          },
        ),
      ),
      body: usersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (snapshot) {
          final users = snapshot.docs.where((doc) => doc.id != myUid).toList();

          // if (users.isEmpty) {
          //   return const Center(child: Text('No other users yet'));
          // }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final userDoc = users[index];
              final username = userDoc['username'] ?? 'Unknown';

              return ListTile(
                leading: CircleAvatar(
                  child: Text(username.isNotEmpty ? username[0].toUpperCase() : '?'),
                ),
                title: Text(username),
                onTap: () async {
                  final chatId = await ref.read(chatRepositoryProvider).getOrCreateChat(userDoc.id);
                  if (context.mounted) {
                    context.pushNamed(
                      AppRouteName.message,
                      pathParameters: {'chatId': chatId},
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}