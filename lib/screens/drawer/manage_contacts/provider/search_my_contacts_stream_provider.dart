import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/contact_user_model.dart';

final searchMyContactsStreamProvider = StreamProvider.family.autoDispose<
    List<ContactUserModel>,
    ({String query, String myId, List<String>? excludeIds})>((ref, params) {
  return ContactsService().searchMyContacts(
    params.query,
    params.myId,
    excludeIds: params.excludeIds,
  );
});
