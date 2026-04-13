import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/contact_user_model.dart';

// A notifier class to manage selected contacts
class SelectedContactsNotifier extends StateNotifier<List<ContactUserModel>> {
  SelectedContactsNotifier() : super([]);

  // Toggle a contact's selection status
  void toggleSelection(ContactUserModel contact) {
    if (isSelected(contact)) {
      state = state
          .where(
              (c) => c.phone.completePhoneNo != contact.phone.completePhoneNo)
          .toList();
    } else {
      state = [...state, contact];
    }
  }

  // Check if a contact is selected
  bool isSelected(ContactUserModel contact) {
    return state
        .any((c) => c.phone.completePhoneNo == contact.phone.completePhoneNo);
  }

  // Clear all selections
  void clearSelection() {
    state = [];
  }

  // Get the count of selected contacts
  int get selectedCount => state.length;

  // Get the list of selected contacts
  List<ContactUserModel> get selectedContacts => state;
}

// Provider for managing selected contacts
final selectedContactsProvider =
    StateNotifierProvider<SelectedContactsNotifier, List<ContactUserModel>>(
        (ref) => SelectedContactsNotifier());

// Provider to check if selection mode is active
final isSelectionModeActiveProvider = Provider<bool>((ref) {
  return ref.watch(selectedContactsProvider).isNotEmpty;
});
