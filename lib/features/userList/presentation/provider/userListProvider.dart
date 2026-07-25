import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectedUidsNotifier extends Notifier<Set<String>>{
  @override
  Set<String> build() {
    return {};
  }

  void toggle(String uid){
    final newSet = {...state};

    if(newSet.contains(uid)){
      newSet.remove(uid);
    }
    else{
      newSet.add(uid);
    }
    state = newSet;
  }

  void clear(){
    state = {};
  }
}

final selectedUidProvider = NotifierProvider<SelectedUidsNotifier, Set<String>>(SelectedUidsNotifier.new);