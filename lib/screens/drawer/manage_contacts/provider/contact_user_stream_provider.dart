import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';

/// Stream provider that emits real-time updates for a contact user model by ID
final contactUserStreamProvider =
    StreamProvider.family<ContactUserModel?, String>(
  (ref, contactId) {
    return ContactsService().streamContactUserById(contactId);
  },
);
