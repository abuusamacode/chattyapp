import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import '../model/chat_filter_model.dart';

class ChatFilterService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  /// Initialize default filters for a new user
  Future<void> initializeDefaultFilters() async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return;

    try {
      final defaultFilters = getDefaultFilters();
      final batch = _firestore.batch();

      for (final filter in defaultFilters) {
        final filterRef = _firestore
            .collection('Users')
            .doc(myId)
            .collection('ChatFilters')
            .doc(filter.id);

        // Only create if doesn't exist
        final exists = await filterRef.get();
        if (!exists.exists) {
          batch.set(filterRef, filter.toJson());
        }
      }

      await batch.commit();
    } catch (e) {
      print('Error initializing default filters: $e');
    }
  }

  // get all filters
  Future<List<ChatFilterModel>> getAllFilters() {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return Future.value([]);

    return _firestore
        .collection('Users')
        .doc(myId)
        .collection('ChatFilters')
        .orderBy('orderIndex')
        .orderBy('createdAt')
        .get()
        .then((snapshot) {
      return snapshot.docs.map((doc) {
        return ChatFilterModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    });
  }

  /// Stream all chat filters for the current user
  Stream<List<ChatFilterModel>> streamChatFilters() {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return Stream.value([]);

    return _firestore
        .collection('Users')
        .doc(myId)
        .collection('ChatFilters')
        .orderBy('orderIndex')
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ChatFilterModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    });
  }

  /// Create a new custom chat filter
  Future<void> createChatFilter({
    required String name,
    required ChatFilterType type,
    List<String> includedChatIds = const [],
    List<String> includedContactIds = const [],
    List<String> includedGroupIds = const [],
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }

    try {
      // Generate unique ID
      final filterId = 'filter_${DateTime.now().millisecondsSinceEpoch}';

      // Get current filter count for ordering
      final existingFilters = await _firestore
          .collection('Users')
          .doc(myId)
          .collection('ChatFilters')
          .get();

      final filter = ChatFilterModel(
        id: filterId,
        name: name,
        type: type,
        includedChatIds: includedChatIds,
        includedContactIds: includedContactIds,
        includedGroupIds: includedGroupIds,
        createdAt: DateTime.now(),
        orderIndex: existingFilters.docs.length,
      );

      await _firestore
          .collection('Users')
          .doc(myId)
          .collection('ChatFilters')
          .doc(filterId)
          .set(filter.toJson());

      onSuccess();
    } catch (e) {
      print('Error creating chat filter: $e');
      onFailed(e.toString());
    }
  }

  // create or add to archive filter
  Future<void> createOrAddToArchiveFilter({
    required String chatRoomId,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }
    try {
      // Check if archive filter exists
      final archiveFilterRef = _firestore
          .collection('Users')
          .doc(myId)
          .collection('ChatFilters')
          .doc('archive_filter');

      final archiveFilterDoc = await archiveFilterRef.get();
      List<String> includedChatIds = [];

      if (archiveFilterDoc.exists) {
        final filterData = archiveFilterDoc.data();
        if (filterData != null) {
          final existingFilter = ChatFilterModel.fromJson({
            ...filterData,
            'id': archiveFilterDoc.id,
          });
          includedChatIds = existingFilter.includedChatIds;
        }
      }

      // Add chatRoomId to includedChatIds
      if (!includedChatIds.contains(chatRoomId)) {
        includedChatIds.add(chatRoomId);
      }

      // Update or create the archive filter
      await archiveFilterRef.set(
        ChatFilterModel(
                id: 'archive_filter',
                name: 'Archived',
                type: ChatFilterType.archived,
                includedChatIds: includedChatIds,
                createdAt: DateTime.now(),
                orderIndex: 3,
                isDefault: true,
                updatedAt: DateTime.now())
            .toJson(),
      );

      onSuccess();
    } catch (e) {
      print('Error creating or adding to archive filter: $e');
      onFailed(e.toString());
    }
  }

  /// Remove chat from archive filter (unarchive)
  Future<void> removeFromArchiveFilter({
    required String chatRoomId,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }

    try {
      final archiveFilterRef = _firestore
          .collection('Users')
          .doc(myId)
          .collection('ChatFilters')
          .doc('archive_filter');

      final archiveFilterDoc = await archiveFilterRef.get();
      if (!archiveFilterDoc.exists) {
        onFailed('Archive filter not found');
        return;
      }

      final filterData = archiveFilterDoc.data();
      if (filterData == null) {
        onFailed('Archive filter data is null');
        return;
      }

      final existingFilter = ChatFilterModel.fromJson({
        ...filterData,
        'id': archiveFilterDoc.id,
      });

      // Remove chatRoomId from includedChatIds
      final updatedChatIds = existingFilter.includedChatIds
          .where((id) => id != chatRoomId)
          .toList();

      // Update the archive filter
      await archiveFilterRef.update({
        'includedChatIds': updatedChatIds,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      onSuccess();
    } catch (e) {
      print('Error removing from archive filter: $e');
      onFailed(e.toString());
    }
  }

  /// Update an existing chat filter
  Future<void> updateChatFilter({
    required String filterId,
    String? name,
    List<String>? includedChatIds,
    List<String>? includedContactIds,
    List<String>? includedGroupIds,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }

    try {
      final updateData = <String, dynamic>{
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      if (name != null) updateData['name'] = name;
      if (includedChatIds != null) {
        updateData['includedChatIds'] = includedChatIds;
      }
      if (includedContactIds != null) {
        updateData['includedContactIds'] = includedContactIds;
      }
      if (includedGroupIds != null) {
        updateData['includedGroupIds'] = includedGroupIds;
      }

      await _firestore
          .collection('Users')
          .doc(myId)
          .collection('ChatFilters')
          .doc(filterId)
          .update(updateData);

      onSuccess();
    } catch (e) {
      print('Error updating chat filter: $e');
      onFailed(e.toString());
    }
  }

  /// Delete a chat filter (cannot delete default filters)
  Future<void> deleteChatFilter({
    required String filterId,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }

    try {
      // Check if it's a default filter
      final filterDoc = await _firestore
          .collection('Users')
          .doc(myId)
          .collection('ChatFilters')
          .doc(filterId)
          .get();

      if (!filterDoc.exists) {
        onFailed('Filter not found');
        return;
      }

      final filterData = filterDoc.data()!;
      if (filterData['isDefault'] == true) {
        onFailed('Cannot delete default filters');
        return;
      }

      await _firestore
          .collection('Users')
          .doc(myId)
          .collection('ChatFilters')
          .doc(filterId)
          .delete();

      onSuccess();
    } catch (e) {
      print('Error deleting chat filter: $e');
      onFailed(e.toString());
    }
  }

  /// Reorder chat filters
  Future<void> reorderFilters({
    required List<String> filterIds,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }

    try {
      final batch = _firestore.batch();

      for (int i = 0; i < filterIds.length; i++) {
        final filterRef = _firestore
            .collection('Users')
            .doc(myId)
            .collection('ChatFilters')
            .doc(filterIds[i]);

        batch.update(filterRef, {
          'orderIndex': i,
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        });
      }

      await batch.commit();
      onSuccess();
    } catch (e) {
      print('Error reordering filters: $e');
      onFailed(e.toString());
    }
  }

  /// Create filter from custom contact list
  Future<void> createFilterFromContactList({
    required String listName,
    required List<String> contactIds,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    await createChatFilter(
      name: listName,
      type: ChatFilterType.custom,
      includedContactIds: contactIds,
      onSuccess: onSuccess,
      onFailed: onFailed,
    );
  }

  /// Add chat to existing filter
  Future<void> addChatToFilter({
    required String filterId,
    String? chatRoomId,
    String? contactId,
    String? groupId,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }

    try {
      final filterRef = _firestore
          .collection('Users')
          .doc(myId)
          .collection('ChatFilters')
          .doc(filterId);

      final filterDoc = await filterRef.get();
      if (!filterDoc.exists) {
        onFailed('Filter not found');
        return;
      }

      final filterData = filterDoc.data()!;
      final filter = ChatFilterModel.fromJson({...filterData, 'id': filterId});

      final updatedFilter = filter.copyWith(
        includedChatIds: chatRoomId != null
            ? [...filter.includedChatIds, chatRoomId]
            : filter.includedChatIds,
        includedContactIds: contactId != null
            ? [...filter.includedContactIds, contactId]
            : filter.includedContactIds,
        includedGroupIds: groupId != null
            ? [...filter.includedGroupIds, groupId]
            : filter.includedGroupIds,
        updatedAt: DateTime.now(),
      );

      await filterRef.update(updatedFilter.toJson());
      onSuccess();
    } catch (e) {
      print('Error adding chat to filter: $e');
      onFailed(e.toString());
    }
  }

  /// Remove chat from filter
  Future<void> removeChatFromFilter({
    required String filterId,
    String? chatRoomId,
    String? contactId,
    String? groupId,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }

    try {
      final filterRef = _firestore
          .collection('Users')
          .doc(myId)
          .collection('ChatFilters')
          .doc(filterId);

      final filterDoc = await filterRef.get();
      if (!filterDoc.exists) {
        onFailed('Filter not found');
        return;
      }

      final filterData = filterDoc.data()!;
      final filter = ChatFilterModel.fromJson({...filterData, 'id': filterId});

      final updatedFilter = filter.copyWith(
        includedChatIds: chatRoomId != null
            ? filter.includedChatIds.where((id) => id != chatRoomId).toList()
            : filter.includedChatIds,
        includedContactIds: contactId != null
            ? filter.includedContactIds.where((id) => id != contactId).toList()
            : filter.includedContactIds,
        includedGroupIds: groupId != null
            ? filter.includedGroupIds.where((id) => id != groupId).toList()
            : filter.includedGroupIds,
        updatedAt: DateTime.now(),
      );

      await filterRef.update(updatedFilter.toJson());
      onSuccess();
    } catch (e) {
      print('Error removing chat from filter: $e');
      onFailed(e.toString());
    }
  }
}
