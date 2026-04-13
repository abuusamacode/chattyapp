import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/contact_user_model.dart';

final searchContactsStreamProvider = StreamProvider.family
    .autoDispose<List<ContactUserModel>, (String query, String myId)>(
        (ref, args) {
  final (query, myId) = args;
  return ContactsService().searchContacts(query, myId);
});
