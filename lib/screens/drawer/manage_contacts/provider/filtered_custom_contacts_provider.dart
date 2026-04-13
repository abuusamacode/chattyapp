import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/contact_user_model.dart';
import '../provider/contact_filters_provider.dart';
import '../service/contacts_service.dart';

/// Provider that filters and sorts custom contact list users based on active-only and alphabetical sort flags
final filteredAndSortedCustomContactsProvider = StreamProvider.family<
    List<ContactUserModel>,
    ({String listName, bool searchActive, String? searchQuery})>((
  ref,
  params,
) {
  print(
      '[filteredAndSortedCustomContactsProvider] Started with searchActive=${params.searchActive}, query=${params.searchQuery}');

  // Get the underlying stream directly from the service based on whether we're searching
  final contactStream =
      params.searchActive && (params.searchQuery?.isNotEmpty ?? false)
          ? ContactsService().searchCustomContactListUsers(
              listName: params.listName,
              query: params.searchQuery ?? '',
            )
          : ContactsService().streamCustomContactListUsers(params.listName);

  // Return a stream that processes contacts
  return contactStream.map((contacts) {
    print(
        '[filteredAndSortedCustomContactsProvider] Processing ${contacts.length} contacts');

    final alphabeticalSort = ref.watch(alphabeticalSortProvider);
    var filtered = List<ContactUserModel>.from(contacts);

    // Sort alphabetically if needed
    if (alphabeticalSort) {
      filtered.sort((a, b) => a.name.name.compareTo(b.name.name));
    }

    print(
        '[filteredAndSortedCustomContactsProvider] Returning ${filtered.length} contacts');
    return filtered;
  });
});

/// NOTE: Active contact filtering has been removed due to causing infinite rebuild loops.
/// The previous implementation called ref.watch() inside an async* generator loop,
/// creating circular dependencies with realtime status providers.
/// To re-enable active filtering in the future, use a different architecture such as:
/// 1. A separate provider that pre-filters contacts before the main provider
/// 2. Memoization of status checks to prevent recreating watch dependencies
/// 3. A hybrid approach using Future.wait() instead of looping with ref.watch()
