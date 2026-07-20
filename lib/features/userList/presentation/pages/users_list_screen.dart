// users_list_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/AppRouteName.dart';
import '../../../authentication/presentation/provider/auth_providers.dart';
import '../../../chatList/presentation/provider/chatProvider.dart';
import '../../../profile/presentation/provider/user_providers.dart';

final allUsersProvider = StreamProvider((ref) {
  final firestore = ref.watch(firestoreProvider);
  return firestore.collection('users').snapshots();
});

class UsersListScreen extends ConsumerWidget {
  const UsersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider);
    final myUid = ref.watch(currentUserProvider)?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('New Chat')),
      body: usersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (snapshot) {
          final users = snapshot.docs.where((doc) => doc.id != myUid).toList();

          if (users.isEmpty) {
            return const Center(child: Text('No other users yet'));
          }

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
                    context.goNamed(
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