import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:convert';
import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/app_data/service/encryption/media_encryption_service.dart';
import 'package:chattik/local_database/local_database_helper.dart';

/// Service to report chats and groups. It collects the last 10 messages
/// (if available) and writes a document into `reported_chats` or
/// `reported_groups` with reporter info, reason and message snapshots.
class ReportService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseDatabase _rtDb = FirebaseDatabase.instance;

  /// Fetch last messages for chat or group. For groups, tries Realtime DB first.
  static Future<List<Map<String, dynamic>>> _fetchLastMessages(
      {required String id, required bool isGroup}) async {
    if (isGroup) {
      return _fetchGroupMessages(id);
    } else {
      return _fetchChatMessages(id);
    }
  }

  /// Fetch individual chat messages from Firestore.
  static Future<List<Map<String, dynamic>>> _fetchChatMessages(
      String chatRoomId) async {
    final candidateRoots = [
      'chats',
      'groupChats',
      'groups',
    ];

    for (final root in candidateRoots) {
      try {
        final coll =
            _db.collection(root).doc(chatRoomId).collection('messages');
        final snap =
            await coll.orderBy('timestamp', descending: true).limit(10).get();
        if (snap.docs.isNotEmpty) {
          return await _buildMessageList(
            docs: snap.docs,
            identifier: chatRoomId,
            isGroup: false,
          );
        }
      } catch (e) {
        // ignore and try next path
      }
    }

    // If Firestore didn't return any messages, try local Isar DB
    return await _fetchLocalMessages(chatRoomId, isGroup: false);
  }

  /// Fetch group messages from Realtime Database.
  static Future<List<Map<String, dynamic>>> _fetchGroupMessages(
      String groupId) async {
    try {
      final ref = _rtDb.ref('groupChats/$groupId/messages');
      final snapshot =
          await ref.orderByChild('timestamp').limitToLast(10).get();

      if (snapshot.exists) {
        final messages = <Map<String, dynamic>>[];
        final values = snapshot.value as Map<dynamic, dynamic>?;
        if (values != null) {
          // Realtime DB returns newest last, so reverse
          final entries = values.entries.toList().reversed;
          for (final entry in entries) {
            final messageData = Map<String, dynamic>.from(entry.value as Map);
            final messageId = entry.key as String;

            String? decryptedContent;
            try {
              final rawContent = messageData['message'] ?? '';
              if (rawContent is String && rawContent.isNotEmpty) {
                final dec = StringEncryptionService.decryptData(
                    encryptedData: rawContent, identifier: groupId);
                decryptedContent = dec.isEmpty ? rawContent : dec;
              }
            } catch (_) {
              decryptedContent = messageData['message'];
            }

            Map<String, dynamic>? mediaMeta;
            if (messageData.containsKey('downloadUrl') ||
                messageData.containsKey('mediaUrl')) {
              final downloadUrl =
                  messageData['downloadUrl'] ?? messageData['mediaUrl'];
              final iv = messageData['iv'] ?? messageData['mediaIv'];
              final mime = messageData['mime'] ?? messageData['contentType'];
              final documentName =
                  messageData['documentName'] ?? messageData['name'];

              mediaMeta = {
                'downloadUrl': downloadUrl,
                'iv': iv,
                'mime': mime,
                'documentName': documentName,
              };

              try {
                final processed = await _processAndUploadMedia(
                    chatRoomId: groupId,
                    messageId: messageId,
                    downloadUrl: downloadUrl,
                    ivBase64: iv,
                    mime: mime,
                    documentName: documentName);
                if (processed != null) mediaMeta = processed;
              } catch (_) {}
            }

            messages.add({
              'id': messageId,
              'senderUid': messageData['senderId'] ?? messageData['from'],
              'timestamp': messageData['timestamp'],
              'type': messageData['type'],
              'content': decryptedContent,
              'rawContent': messageData['message'],
              'media': mediaMeta,
            });

            if (messages.length >= 10) break;
          }

          if (messages.isNotEmpty) return messages;
        }
      }
    } catch (e) {
      // ignore and try local DB
    }

    // If Realtime DB didn't return messages, try local Isar DB
    return await _fetchLocalMessages(groupId, isGroup: true);
  }

  /// Build message list from Firestore documents.
  static Future<List<Map<String, dynamic>>> _buildMessageList({
    required List<QueryDocumentSnapshot> docs,
    required String identifier,
    required bool isGroup,
  }) async {
    final list = <Map<String, dynamic>>[];

    for (final d in docs) {
      final data = d.data() as Map<String, dynamic>;
      final rawContent = data['content'] ?? data['message'];

      String? decryptedContent;
      try {
        if (rawContent is String && rawContent.isNotEmpty) {
          final dec = StringEncryptionService.decryptData(
              encryptedData: rawContent, identifier: identifier);
          decryptedContent = dec.isEmpty ? rawContent : dec;
        }
      } catch (_) {
        decryptedContent = rawContent is String ? rawContent : null;
      }

      Map<String, dynamic>? mediaMeta;
      if (data.containsKey('downloadUrl') || data.containsKey('mediaUrl')) {
        final downloadUrl = data['downloadUrl'] ?? data['mediaUrl'];
        final iv = data['iv'] ?? data['mediaIv'];
        final mime = data['mime'] ?? data['contentType'];
        final documentName = data['documentName'] ?? data['name'];

        mediaMeta = {
          'downloadUrl': downloadUrl,
          'iv': iv,
          'mime': mime,
          'documentName': documentName,
        };

        try {
          final processed = await _processAndUploadMedia(
              chatRoomId: identifier,
              messageId: d.id,
              downloadUrl: downloadUrl,
              ivBase64: iv,
              mime: mime,
              documentName: documentName);
          if (processed != null) mediaMeta = processed;
        } catch (_) {}
      }

      list.add({
        'id': d.id,
        'senderUid': data['senderUid'] ?? data['senderPhone'] ?? data['from'],
        'timestamp': data['timestamp'],
        'type': data['type'],
        'content': decryptedContent,
        'rawContent': rawContent,
        'media': mediaMeta,
      });
    }

    // If we have fewer than 10, try to top-up from local DB
    if (list.length < 10) {
      final localMessages =
          await _fetchLocalMessages(identifier, isGroup: isGroup);
      final existingIds = list.map((e) => e['id'] as String?).toSet();
      for (final lm in localMessages) {
        if (list.length >= 10) break;
        if (existingIds.contains(lm['id'])) continue;
        list.add(lm);
      }
    }

    return list;
  }

  /// Fetch messages from local Drift database.
  static Future<List<Map<String, dynamic>>> _fetchLocalMessages(String id,
      {required bool isGroup}) async {
    try {
      final db = LocalDatabaseHelper.database;

      if (isGroup) {
        final localListAll =
            await db.localGroupMessagesDao.getMessagesByGroupId(id);
        final localList = localListAll.take(10).toList();

        final out = <Map<String, dynamic>>[];
        for (final lm in localList) {
          String? decryptedContent;
          try {
            if (lm.message.isNotEmpty) {
              final dec = StringEncryptionService.decryptData(
                  encryptedData: lm.message, identifier: id);
              decryptedContent = dec.isEmpty ? lm.message : dec;
            }
          } catch (_) {
            decryptedContent = lm.message;
          }

          Map<String, dynamic>? mediaMeta;
          if (lm.mediaJson != null && lm.mediaJson!.isNotEmpty) {
            try {
              final mediaMap =
                  jsonDecode(lm.mediaJson!) as Map<String, dynamic>;
              mediaMeta = {
                'downloadUrl': mediaMap['url'],
                'iv': mediaMap['iv'],
                'localPath': mediaMap['localPath'],
                'documentName': mediaMap['documentName'],
              };
            } catch (_) {
              mediaMeta = null;
            }
          }

          if (mediaMeta != null) {
            try {
              final processed = await _processAndUploadMedia(
                  chatRoomId: id,
                  messageId: lm.messageId,
                  downloadUrl: mediaMeta['downloadUrl'] as String?,
                  ivBase64: mediaMeta['iv'] as String?,
                  mime: null,
                  documentName: mediaMeta['documentName'] as String?);
              if (processed != null) mediaMeta = processed;
            } catch (_) {}
          }

          out.add({
            'id': lm.messageId,
            'senderUid': lm.senderId,
            'timestamp': lm.timestamp,
            'type': lm.type,
            'content': decryptedContent,
            'rawContent': lm.message,
            'media': mediaMeta,
          });
        }
        return out;
      } else {
        final localListAll =
            await db.localMessagesDao.getMessagesByChatRoom(id);
        final localList = localListAll.take(10).toList();

        final out = <Map<String, dynamic>>[];
        for (final lm in localList) {
          String? decryptedContent;
          try {
            if (lm.message.isNotEmpty) {
              final dec = StringEncryptionService.decryptData(
                  encryptedData: lm.message, identifier: id);
              decryptedContent = dec.isEmpty ? lm.message : dec;
            }
          } catch (_) {
            decryptedContent = lm.message;
          }

          Map<String, dynamic>? mediaMeta;
          if (lm.mediaJson != null && lm.mediaJson!.isNotEmpty) {
            try {
              final mediaMap =
                  jsonDecode(lm.mediaJson!) as Map<String, dynamic>;
              mediaMeta = {
                'downloadUrl': mediaMap['url'],
                'iv': mediaMap['iv'],
                'localPath': mediaMap['localPath'],
                'documentName': mediaMap['documentName'],
              };
            } catch (_) {
              mediaMeta = null;
            }
          }

          if (mediaMeta != null) {
            try {
              final processed = await _processAndUploadMedia(
                  chatRoomId: id,
                  messageId: lm.messageId,
                  downloadUrl: mediaMeta['downloadUrl'] as String?,
                  ivBase64: mediaMeta['iv'] as String?,
                  mime: null,
                  documentName: mediaMeta['documentName'] as String?);
              if (processed != null) mediaMeta = processed;
            } catch (_) {}
          }

          out.add({
            'id': lm.messageId,
            'senderUid': lm.senderId,
            'timestamp': lm.timestamp,
            'type': lm.type,
            'content': decryptedContent,
            'rawContent': lm.message,
            'media': mediaMeta,
          });
        }
        return out;
      }
    } catch (e) {
      return [];
    }
  }

  /// Fire-and-forget report for individual chat.
  static void reportChat({
    required String chatRoomId,
    required String reporterId,
    required String reason,
    String? details,
    VoidCallback? onSuccess,
    Function(String)? onError,
  }) {
    _reportChatAsync(
      chatRoomId: chatRoomId,
      reporterId: reporterId,
      reason: reason,
      details: details,
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  /// Async implementation of reportChat (fire-and-forget).
  static Future<void> _reportChatAsync({
    required String chatRoomId,
    required String reporterId,
    required String reason,
    String? details,
    VoidCallback? onSuccess,
    Function(String)? onError,
  }) async {
    try {
      final messages = await _fetchLastMessages(id: chatRoomId, isGroup: false);

      await _db.collection('reported_chats').doc(chatRoomId).set({
        'reportedAt': FieldValue.serverTimestamp(),
        'reporterId': reporterId,
        'reason': reason,
        'details': details,
        'messages': messages,
        'chatRoomId': chatRoomId,
      }, SetOptions(merge: true));

      onSuccess?.call();
    } catch (e) {
      onError?.call(e.toString());
    }
  }

  /// Fire-and-forget report for group.
  static void reportGroup({
    required String groupId,
    required String reporterId,
    required String reason,
    String? details,
    VoidCallback? onSuccess,
    Function(String)? onError,
  }) {
    _reportGroupAsync(
      groupId: groupId,
      reporterId: reporterId,
      reason: reason,
      details: details,
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  /// Async implementation of reportGroup (fire-and-forget).
  static Future<void> _reportGroupAsync({
    required String groupId,
    required String reporterId,
    required String reason,
    String? details,
    VoidCallback? onSuccess,
    Function(String)? onError,
  }) async {
    try {
      final messages = await _fetchLastMessages(id: groupId, isGroup: true);

      // Get group participants and their phone numbers
      List<Map<String, dynamic>> participants = [];
      try {
        final db = LocalDatabaseHelper.database;
        final participantsList = await db.localChatParticipantsDao
            .getParticipantsByChatRoom(groupId);
        participants =
            participantsList.map((p) => {'phone': p.userId}).toList();
      } catch (_) {}

      await _db.collection('reported_groups').doc(groupId).set({
        'reportedAt': FieldValue.serverTimestamp(),
        'reporterId': reporterId,
        'reason': reason,
        'details': details,
        'messages': messages,
        'groupId': groupId,
        'participants': participants,
      }, SetOptions(merge: true));

      onSuccess?.call();
    } catch (e) {
      onError?.call(e.toString());
    }
  }

  /// Download, decrypt and upload media for reported messages.
  /// Returns a media metadata map with `reportedStorageUrl` when successful.
  static Future<Map<String, dynamic>?> _processAndUploadMedia({
    required String chatRoomId,
    required String messageId,
    required String? downloadUrl,
    required String? ivBase64,
    String? mime,
    String? documentName,
  }) async {
    if (downloadUrl == null || ivBase64 == null) return null;
    try {
      final file = await MediaEncryptionService().decryptFromDownloadUrl(
        downloadUrl: downloadUrl,
        ivBase64: ivBase64,
        identifier: chatRoomId,
      );
      if (file == null) return null;

      final bytes = await file.readAsBytes();

      String ext = '';
      if (documentName != null && documentName.contains('.')) {
        ext = '.${documentName.split('.').last}';
      } else if (mime != null && mime.contains('/')) {
        ext = '.${mime.split('/').last}';
      }

      final path = 'ReportedMedia/$chatRoomId/$messageId$ext';
      final ref = FirebaseStorage.instance.ref().child(path);
      final metadata =
          mime != null ? SettableMetadata(contentType: mime) : null;

      if (metadata != null) {
        await ref.putData(bytes, metadata);
      } else {
        await ref.putData(bytes);
      }

      final uploadedUrl = await ref.getDownloadURL();

      // Cleanup: delete local decrypted file after successful upload
      try {
        await file.delete();
      } catch (_) {
        // Ignore cleanup errors
      }

      return {
        'reportedStorageUrl': uploadedUrl,
        'uploadedPath': path,
        'originalDownloadUrl': downloadUrl,
        'mime': mime,
        'documentName': documentName,
      };
    } catch (e) {
      return null;
    }
  }
}
