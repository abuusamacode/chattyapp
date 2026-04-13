import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';

class AddMembersNotifier extends StateNotifier<List<ContactUserModel>> {
  AddMembersNotifier() : super([]);

  void addContact(ContactUserModel contact) {
    if (!state.contains(contact)) {
      state = [...state, contact];
    }
  }

  void removeContact(ContactUserModel contact) {
    state = state
        .where((c) => c.phone.completePhoneNo != contact.phone.completePhoneNo)
        .toList();
  }

  void clearSelection() {
    state = [];
  }

  bool isSelected(ContactUserModel contact) {
    return state
        .any((c) => c.phone.completePhoneNo == contact.phone.completePhoneNo);
  }

  void toggleContact(ContactUserModel contact) {
    if (isSelected(contact)) {
      removeContact(contact);
    } else {
      addContact(contact);
    }
  }
}

final addMembersProvider =
    StateNotifierProvider<AddMembersNotifier, List<ContactUserModel>>(
  (ref) => AddMembersNotifier(),
);
