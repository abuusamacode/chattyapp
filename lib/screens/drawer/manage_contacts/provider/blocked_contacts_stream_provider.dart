import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/contact_user_model.dart';

final blockedContactsStreamProvider = StreamProvider.family<List<ContactUserModel>, String>((ref, myId) {
  return ContactsService().fetchBlockedContacts(myId);
});
