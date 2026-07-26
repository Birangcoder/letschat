import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/presentation/provider/auth_providers.dart';
import '../../data/repositiory/userSearch.dart'
    show allUsersProvider, groupParticipantsProvider, searchQueryProvider;
import 'package:flutter/material.dart';

import '../provider/userListProvider.dart';

class UserList extends ConsumerWidget {
  final String? chatId;

  const UserList({super.key, this.chatId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(searchQueryProvider);
    final usersAsync = ref.watch(allUsersProvider(searchQuery));
    final myUid = ref.watch(currentUserProvider)?.uid;

    // Only relevant when adding to an existing group.
    final participants = chatId == null
        ? const <String>[]
        : ref.watch(groupParticipantsProvider(chatId!)).value ??
              const <String>[];

    return usersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (snapshot) {
        final users = snapshot.docs
            .where((doc) => doc.id != myUid)
            .where((doc) => !participants.contains(doc.id))
            .toList();

        if (users.isEmpty) {
          return const Center(child: Text('No other users yet'));
        }

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final userDoc = users[index];
            final username = userDoc['username'] ?? 'Unknown';
            final selected = ref.watch(selectedUidProvider);
            final isSelected = selected.contains(userDoc.id);

            return CheckboxListTile(
              value: isSelected,
              onChanged: (checked) {
                ref.read(selectedUidProvider.notifier).toggle(userDoc.id);
              },
              secondary: CircleAvatar(
                child: Text(
                  username.isNotEmpty ? username[0].toUpperCase() : '?',
                ),
              ),
              title: Text(username),
            );
          },
        );
      },
    );
  }
}
