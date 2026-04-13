import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../service/contact_lookup_service.dart';

// Provider for the ContactLookupService instance
final contactLookupServiceProvider = Provider<ContactLookupService>((ref) {
  return ContactLookupService();
});

// Stream provider for email canFind setting
final emailCanFindStreamProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(contactLookupServiceProvider);
  return service.emailCanFindStream();
});

// Stream provider for phone canFind setting
final phoneCanFindStreamProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(contactLookupServiceProvider);
  return service.phoneCanFindStream();
});

// Stream provider for contact request permission setting
final contactRequestPermissionStreamProvider =
    StreamProvider<ContactRequestPermission>((ref) {
  final service = ref.watch(contactLookupServiceProvider);
  return service.contactRequestPermissionStream();
});
