import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/chat_filter_model.dart';
import '../service/chat_filter_service.dart';

// Provider for the ChatFilterService instance
final chatFilterServiceProvider = Provider<ChatFilterService>((ref) {
  return ChatFilterService();
});

// Stream provider for all chat filters with fallback to default filters
final chatFiltersStreamProvider = StreamProvider<List<ChatFilterModel>>((ref) {
  final service = ref.watch(chatFilterServiceProvider);
  return service.streamChatFilters().map((filters) {
    // If no filters exist, return default filters
    if (filters.isEmpty) {
      return getDefaultFilters();
    }
    return filters;
  }).handleError((error) {
    // On error, return default filters
    print('Error streaming filters: $error');
    return getDefaultFilters();
  });
});

// State provider for currently selected filter
final selectedChatFilterProvider =
    StateProvider<ChatFilterModel?>((ref) => null);

// Provider to get the currently selected filter or default to "All"
final currentChatFilterProvider = Provider<ChatFilterModel>((ref) {
  final selectedFilter = ref.watch(selectedChatFilterProvider);
  final allFilters = ref.watch(chatFiltersStreamProvider);

  if (selectedFilter != null) {
    return selectedFilter;
  }

  // Default to "All" filter if no filter is selected
  return allFilters.when(
    data: (filters) {
      // Ensure we always have an "All" filter
      final allFilter = filters.firstWhere(
        (filter) => filter.type == ChatFilterType.all,
        orElse: () => getDefaultFilters().first,
      );

      // Auto-select the "All" filter if none is selected
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (ref.read(selectedChatFilterProvider) == null) {
          ref.read(selectedChatFilterProvider.notifier).state = allFilter;
        }
      });

      return allFilter;
    },
    loading: () => getDefaultFilters().first,
    error: (_, __) => getDefaultFilters().first,
  );
});

// Enhanced provider to check if filters are initialized with retry logic
final filtersInitializedProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(chatFilterServiceProvider);

  try {
    await service.initializeDefaultFilters();

    // Wait a moment for the stream to update
    await Future.delayed(const Duration(milliseconds: 500));

    // Verify that filters were actually created
    final filters = await ref.read(chatFiltersStreamProvider.future);

    return filters.isNotEmpty;
  } catch (e) {
    print('Error initializing filters: $e');
    // Even if initialization fails, we can still use default filters
    return true;
  }
});

// Provider that ensures filters are available and handles auto-refresh
final ensureFiltersProvider =
    Provider.autoDispose<List<ChatFilterModel>>((ref) {
  final filtersAsync = ref.watch(chatFiltersStreamProvider);

  return filtersAsync.when(
    data: (filters) {
      // The stream provider already handles adding default filters when empty,
      // so we just return the filters as-is to avoid duplication
      return filters;
    },
    loading: () => getDefaultFilters(),
    error: (_, __) => getDefaultFilters(),
  );
});

// Enhanced notifier that automatically invalidates stream provider
class ChatFilterNotifier
    extends AutoDisposeAsyncNotifier<List<ChatFilterModel>> {
  late ChatFilterService _service;

  @override
  Future<List<ChatFilterModel>> build() async {
    _service = ChatFilterService();
    return await _service.getAllFilters();
  }

  Future<void> createFilter({
    required String name,
    required ChatFilterType type,
    List<String> includedChatIds = const [],
    List<String> includedContactIds = const [],
    List<String> includedGroupIds = const [],
  }) async {
    try {
      await _service.createChatFilter(
        name: name,
        type: type,
        includedChatIds: includedChatIds,
        includedContactIds: includedContactIds,
        includedGroupIds: includedGroupIds,
        onSuccess: () {
          // Invalidate both this provider and the stream provider to refresh UI
          ref.invalidateSelf();
          ref.invalidate(chatFiltersStreamProvider);
        },
        onFailed: (error) {
          // Handle error if needed
          print('Failed to create filter: $error');
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // create or add to archive filter
  Future<void> createOrAddToArchiveFilter({
    required String chatRoomId,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    try {
      await _service.createOrAddToArchiveFilter(
        chatRoomId: chatRoomId,
        onSuccess: () {
          // Invalidate both this provider and the stream provider to refresh UI
          ref.invalidateSelf();
          ref.invalidate(chatFiltersStreamProvider);
          if (onSuccess != null) {
            onSuccess();
          }
        },
        onFailed: (error) {
          print('Failed to create or add to archive filter: $error');
          // if (onFailed != null) {
          //   onFailed(error);
          // }
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Remove chat from archive filter (unarchive)
  Future<void> removeFromArchiveFilter({
    required String chatRoomId,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    try {
      await _service.removeFromArchiveFilter(
        chatRoomId: chatRoomId,
        onSuccess: () {
          // Invalidate both this provider and the stream provider to refresh UI
          ref.invalidateSelf();
          ref.invalidate(chatFiltersStreamProvider);
          if (onSuccess != null) {
            onSuccess();
          }
        },
        onFailed: (error) {
          print('Failed to remove from archive filter: $error');
          if (onFailed != null) {
            onFailed(error);
          }
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateFilter({
    required String filterId,
    required String name,
    List<String> includedChatIds = const [],
    List<String> includedContactIds = const [],
    List<String> includedGroupIds = const [],
  }) async {
    try {
      await _service.updateChatFilter(
        filterId: filterId,
        name: name,
        includedChatIds: includedChatIds,
        includedContactIds: includedContactIds,
        includedGroupIds: includedGroupIds,
        onSuccess: () {
          // Invalidate both this provider and the stream provider to refresh UI
          ref.invalidateSelf();
          ref.invalidate(chatFiltersStreamProvider);
        },
        onFailed: (error) {
          // Handle error if needed
          print('Failed to update filter: $error');
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteFilter(String filterId) async {
    try {
      await _service.deleteChatFilter(
        filterId: filterId,
        onSuccess: () {
          // Invalidate both this provider and the stream provider to refresh UI
          ref.invalidateSelf();
          ref.invalidate(chatFiltersStreamProvider);
        },
        onFailed: (error) {
          // Handle error if needed
          print('Failed to delete filter: $error');
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // Create a filter from a contact list
  Future<void> createFilterFromContactList({
    required String listName,
    required List<String> contactIds,
  }) async {
    try {
      await _service.createFilterFromContactList(
        listName: listName,
        contactIds: contactIds,
        onSuccess: () {
          // Invalidate both this provider and the stream provider to refresh UI
          ref.invalidateSelf();
          ref.invalidate(chatFiltersStreamProvider);
        },
        onFailed: (error) {
          // Handle error if needed
          print('Failed to create filter from contact list: $error');
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // Reorder chat filters
  Future<void> reorderFilters(List<String> filterIds) async {
    try {
      await _service.reorderFilters(
        filterIds: filterIds,
        onSuccess: () {
          // Invalidate both this provider and the stream provider to refresh UI
          ref.invalidateSelf();
          ref.invalidate(chatFiltersStreamProvider);
        },
        onFailed: (error) {
          // Handle error if needed
          print('Failed to reorder filters: $error');
        },
      );
    } catch (e) {
      rethrow;
    }
  }
}

final chatFilterNotifierProvider =
    AutoDisposeAsyncNotifierProvider<ChatFilterNotifier, List<ChatFilterModel>>(
  () => ChatFilterNotifier(),
);
