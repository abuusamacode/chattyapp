import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/app_data/model/user_visibility_status.dart';
import 'package:chattik/app_data/provider/user_visibility_provider.dart';
import '../model/contact_user_model.dart';
import '../provider/contact_filters_provider.dart';
import '../service/contacts_service.dart';

/// Provider that filters and sorts contacts based on active-only and alphabetical sort flags
final filteredAndSortedContactsProvider = StreamProvider.family<
    List<ContactUserModel>,
    ({String myId, bool searchActive, String? searchQuery})>((
  ref,
  params,
) {
  print(
      '[filteredAndSortedContactsProvider] Started with searchActive=${params.searchActive}, query=${params.searchQuery}');

  final activeOnlyFilter = ref.watch(activeOnlyFilterProvider);
  final alphabeticalSort = ref.watch(alphabeticalSortProvider);

  // Get the underlying stream directly from the service based on whether we're searching
  final contactStream =
      params.searchActive && (params.searchQuery?.isNotEmpty ?? false)
          ? ContactsService().searchMyContacts(
              params.searchQuery ?? '',
              params.myId,
              excludeIds: null,
            )
          : ContactsService().fetchMyContacts(
              myId: params.myId,
              excludeIds: null,
            );

  // Return a stream that processes contacts
  return contactStream.map((contacts) {
    print(
        '[filteredAndSortedContactsProvider] Processing ${contacts.length} contacts');

    var filtered = List<ContactUserModel>.from(contacts);

    // Apply active filter if enabled
    if (activeOnlyFilter) {
      print('[filteredAndSortedContactsProvider] Applying active filter');
      filtered = _filterActiveContacts(filtered, ref);
    }

    // Sort alphabetically if needed
    if (alphabeticalSort) {
      filtered.sort((a, b) => a.name.name.compareTo(b.name.name));
    }

    print(
        '[filteredAndSortedContactsProvider] Returning ${filtered.length} contacts');
    return filtered;
  });
});

/// Helper function to filter only active contacts
/// This checks the current state of the visibility provider
List<ContactUserModel> _filterActiveContacts(
  List<ContactUserModel> contacts,
  Ref ref,
) {
  final activeContacts = <ContactUserModel>[];

  for (final contact in contacts) {
    try {
      final statusAsync =
          ref.watch(userRealtimeStatusProvider(contact.phone.completePhoneNo));

      final isActive = statusAsync.when(
        data: (data) {
          if (data.isEmpty) return false;
          final status = data['status'] ?? 'offline';
          final visibilityStatus = VisibilityStatus.fromString(status);

          // Treat as "active" if online, away, doNotDisturb, or systemGenerated
          return [
            VisibilityStatus.online,
            VisibilityStatus.away,
            VisibilityStatus.doNotDisturb,
            VisibilityStatus.systemGenerated,
          ].contains(visibilityStatus);
        },
        error: (_, __) => false,
        loading: () => false,
      );

      if (isActive) {
        activeContacts.add(contact);
      }
    } catch (_) {
      // If we can't determine status, skip the contact
    }
  }

  return activeContacts;
}

/// NOTE: Active contact filtering has been removed due to causing infinite rebuild loops.
/// The previous implementation called ref.watch() inside an async* generator loop,
/// creating circular dependencies with realtime status providers.
/// To re-enable active filtering in the future, use a different architecture such as:
/// 1. A separate provider that pre-filters contacts before the main provider
/// 2. Memoization of status checks to prevent recreating watch dependencies
/// 3. A hybrid approach using Future.wait() instead of looping with ref.watch()
