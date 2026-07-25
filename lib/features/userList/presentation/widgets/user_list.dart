import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/presentation/provider/auth_providers.dart';
import '../../data/repositiory/userSearch.dart' show allUsersProvider;
import 'package:flutter/material.dart';

import '../provider/userListProvider.dart';

class UserList extends ConsumerWidget{
  const UserList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider(''));
    final myUid = ref.watch(currentUserProvider)?.uid;

    return usersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (snapshot) {
        final users = snapshot.docs
            .where((doc) => doc.id != myUid)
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