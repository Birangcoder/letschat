import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/repositiory/addUserInGroupRepository.dart';

final addUserInGroupRepositoryProvider = Provider<AddUserInGroupRepository>((ref){
  return AddUserInGroupRepository();
});

final isAddingUserProvider = StateProvider.autoDispose<bool>((ref) => false);