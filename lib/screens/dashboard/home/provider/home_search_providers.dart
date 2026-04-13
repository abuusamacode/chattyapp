// filepath: /Users/mac/astuteTech/Chattick/lib/screens/dashboard/home/provider/home_search_providers.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/home_search_result.dart';
import '../service/home_search_service.dart';

// Query state
final homeSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

// Expose service
final _homeSearchServiceProvider =
    Provider.autoDispose<HomeSearchService>((ref) => HomeSearchService());

// Fix debounce race condition and improve error handling
final homeSearchResultProvider =
    FutureProvider.autoDispose<HomeSearchResult>((ref) async {
  final query = ref.watch(homeSearchQueryProvider);
  if (query.trim().isEmpty) return HomeSearchResult.empty;

  // Improved debounce with cancellation token
  final completer = Completer<void>();
  final timer = Timer(const Duration(milliseconds: 350), () {
    if (!completer.isCompleted) completer.complete();
  });

  ref.onDispose(() {
    timer.cancel();
    if (!completer.isCompleted) {
      completer.complete(); // Complete normally, don't error
    }
  });

  try {
    await completer.future;
  } catch (_) {
    // Handle cancellation gracefully
    return HomeSearchResult.empty;
  }

  // Check if query is still current after debounce
  if (ref.read(homeSearchQueryProvider) != query) {
    return HomeSearchResult.empty;
  }

  final service = ref.read(_homeSearchServiceProvider);
  return service.searchAll(query);
});
