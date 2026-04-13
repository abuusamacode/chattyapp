import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../drawer/manage_contacts/model/contact_user_model.dart';
import '../service/home_service.dart';

final frequentInteractionStream = StreamProvider.family<List<ContactUserModel>, String>((ref, myId) {
  return HomeService().streamConversationContacts(myId);
});
