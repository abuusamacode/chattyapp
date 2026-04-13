import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider for streaming custom contact lists with their contact counts
final customContactListsStreamProvider = StreamProvider<Map<String, int>>(
  (ref) {
    return ContactsService().streamCustomContactLists();
  },
);
