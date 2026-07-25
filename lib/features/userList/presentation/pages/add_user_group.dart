import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:letschat/core/constants/AppRouteName.dart';
import 'package:letschat/features/userList/presentation/widgets/user_list.dart';

import '../provider/AddUserInGroupRepositoryProvider.dart';
import '../provider/userListProvider.dart';

class AddUserInGroup extends ConsumerWidget {
  final chatId;

  const AddUserInGroup({super.key, required this.chatId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdding = ref.watch(isAddingUserProvider);
    bool _isAdding = false;
    return Scaffold(
      appBar: AppBar(
        title: Text("Add User"),
        actions: [
          TextButton(
            onPressed: isAdding
                ? null
                : () async {
              final selectedUids = ref.read(selectedUidProvider);
              ref.read(isAddingUserProvider.notifier).state = true;
              try {
                await ref
                    .read(addUserInGroupRepositoryProvider)
                    .addUserInGroup(
                  chatId: chatId,
                  uId: selectedUids.toList(),
                );
                if (context.mounted) {
                  context.goNamed(AppRouteName.home);
                }
              } catch (e) {
                // show a snackbar / handle error
              } finally {
                ref.read(isAddingUserProvider.notifier).state = false;
              }
            },
            child: isAdding
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text('Add'),
          ),
        ],
      ),
      body: UserList(),
    );
  }
}
