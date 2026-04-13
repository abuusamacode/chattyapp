import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../service/contacts_service.dart';

final contactRequestStatusProvider =
    StreamProvider.family.autoDispose<Map<String,dynamic>, String>((ref, contactId) {
  return ContactsService().getContactRequestStatus(contactId);
});
