import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/contact_user_model.dart';

// Updated provider that takes an optional list of contact IDs to exclude
final myContactsStreamProvider = StreamProvider.family.autoDispose<
    List<ContactUserModel>, ({String myId, List<String>? excludeIds})>(
  (ref, params) {
    return ContactsService().fetchMyContacts(
      myId: params.myId,
      excludeIds: params.excludeIds,
    );
  },
);
