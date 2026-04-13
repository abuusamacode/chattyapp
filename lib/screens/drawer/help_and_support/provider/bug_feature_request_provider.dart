import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../service/bug_feature_service.dart';
import '../model/bug_feature_request_model.dart';

final bugFeatureServiceProvider = Provider<BugFeatureService>((ref) {
  return BugFeatureService();
});

final bugFeatureRequestsStreamProvider =
    StreamProvider<List<BugFeatureRequestModel>>((ref) {
  final svc = ref.watch(bugFeatureServiceProvider);
  return svc.streamMyRequests();
});

class BugFeatureFormNotifier extends StateNotifier<AsyncValue<void>> {
  BugFeatureFormNotifier(this.ref) : super(const AsyncData(null));
  final Ref ref;

  Future<String> createRequest({
    required String type,
    required String title,
    required String description,
  }) async {
    state = const AsyncLoading();
    try {
      final id = await ref
          .read(bugFeatureServiceProvider)
          .createRequest(type: type, title: title, description: description);
      state = const AsyncData(null);
      return id;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final bugFeatureFormProvider =
    StateNotifierProvider<BugFeatureFormNotifier, AsyncValue<void>>(
        (ref) => BugFeatureFormNotifier(ref));
