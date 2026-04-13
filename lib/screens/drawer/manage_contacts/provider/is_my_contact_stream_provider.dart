import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final isMyContactStreamProvider = StreamProvider.family<bool, String>((ref, contactId) {
  return ContactsService().isMyContact(contactId);
});
