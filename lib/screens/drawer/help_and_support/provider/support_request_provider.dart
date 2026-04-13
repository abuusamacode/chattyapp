// filepath: /Users/mac/astuteTech/Chattick/lib/screens/drawer/help_and_support/provider/support_request_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/support_request_model.dart';
import '../model/support_message_model.dart';
import '../service/support_request_service.dart';

// Service provider
final supportRequestServiceProvider = Provider<SupportRequestService>((ref) {
  return SupportRequestService();
});

// Stream provider for the current user's support requests
final supportRequestsStreamProvider =
    StreamProvider<List<SupportRequestModel>>((ref) {
  final service = ref.watch(supportRequestServiceProvider);
  return service.streamMyRequests();
});

// Stream provider for messages of a specific support request
final supportRequestMessagesProvider =
    StreamProvider.family<List<SupportMessageModel>, String>((ref, requestId) {
  final service = ref.watch(supportRequestServiceProvider);
  return service.streamMessages(requestId);
});

// Notifier to handle creating requests and expose simple loading/error state
class SupportRequestFormNotifier extends StateNotifier<AsyncValue<void>> {
  SupportRequestFormNotifier(this.ref) : super(const AsyncData(null));
  final Ref ref;

  Future<String> createRequest({
    required String category,
    required String subCategory,
    required String subject,
    required String message,
  }) async {
    state = const AsyncLoading();
    try {
      final id =
          await ref.read(supportRequestServiceProvider).createSupportRequest(
                category: category,
                subCategory: subCategory,
                subject: subject,
                message: message,
              );
      state = const AsyncData(null);
      return id;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final supportRequestFormProvider =
    StateNotifierProvider<SupportRequestFormNotifier, AsyncValue<void>>(
        (ref) => SupportRequestFormNotifier(ref));

// Notifier for sending messages
class SupportMessageNotifier extends StateNotifier<AsyncValue<void>> {
  SupportMessageNotifier(this.ref) : super(const AsyncData(null));
  final Ref ref;

  Future<void> sendMessage({
    required String requestId,
    required String message,
  }) async {
    state = const AsyncLoading();
    try {
      await ref.read(supportRequestServiceProvider).sendMessage(
            requestId: requestId,
            message: message,
          );
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final supportMessageProvider =
    StateNotifierProvider<SupportMessageNotifier, AsyncValue<void>>(
        (ref) => SupportMessageNotifier(ref));
