import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';

/// Stream provider that emits the list of contacts in a custom contact list
/// Pass the name of the custom list as the parameter
final customContactListUsersProvider =
    StreamProvider.family.autoDispose<List<ContactUserModel>, String>(
  (ref, listName) {
    return ContactsService().streamCustomContactListUsers(listName);
  },
);

/// Stream provider for searching contacts within a specific custom contact list
/// Pass a record with listName and query as parameters
final searchCustomContactListUsersProvider = StreamProvider.family
    .autoDispose<List<ContactUserModel>, ({String listName, String query})>(
  (ref, params) {
    return ContactsService().searchCustomContactListUsers(
      listName: params.listName,
      query: params.query,
    );
  },
);
