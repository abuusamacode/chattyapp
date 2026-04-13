import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore;
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/app_data/service/points/points_ledger_service.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';

class GiftService {
  Future<void> sendGift({
    required String contactId,
    required String contactName,
    required String myName,
    required int giftPoints,
    required int giftPrice,
    required String giftImagePath,
    required WidgetRef ref,
    required Function(String error) onFailed,
    required Function() onSuccess,
  }) async {
    // Check affordability first to avoid partial success flows
    final myId = AuthService().getCurrentUser()?.phoneNumber;
    if (myId == null) {
      onFailed('Not authenticated');
      return;
    }
    final afford = await PointsLedgerService.instance
        .canAfford(userId: myId, points: giftPrice);
    if (!afford.ok) {
      onFailed(afford.message ?? "You don't have enough points");
      return;
    }

    final functions = FirebaseFunctions.instanceFor(region: 'us-central1');
    String? transferId;

    try {
      final callable = functions.httpsCallable('sendGiftPoints');
      final res = await callable.call({
        'recipientId': contactId,
        'giftPrice': giftPrice,
        'giftPoints': giftPoints,
      });
      final data = res.data as Map<dynamic, dynamic>;
      transferId = data['transferId'] as String?;
      if (transferId == null || transferId.isEmpty) {
        onFailed('Gift transfer failed');
        return;
      }
    } catch (e) {
      AppLogger.instance.e('Gift transfer failed', e);
      onFailed('Unable to transfer gift points');
      return;
    }

    await ChatService().sendMessageWithMedia(
        giftPoints: giftPoints,
        contactId: contactId,
        filePaths: [giftImagePath],
        type: MessageType.gift,
        onSuccess: onSuccess,
        onFailed: (error) async {
          if (transferId != null) {
            try {
              final refund = functions.httpsCallable('refundGiftTransfer');
              await refund.call({'transferId': transferId});
            } catch (_) {}
          }
          onFailed(error);
        },
        ref: ref);
  }

  // fetch gifts from the firebase database
  Future<List<GiftModel>> fetchGifts() async {
    AppLogger.instance.i("Fetching gifts from Firestore");
    try {
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      final snapshot = await firestore.collection('gifts').get();
      return snapshot.docs.map((doc) {
        return GiftModel.fromJson(doc.data());
      }).toList();
    } catch (e) {
      AppLogger.instance.e("Error fetching gifts: $e");
      return [];
    }
  }

  // fetch gift categories from the firebase database
  Future<List<String>> fetchGiftCategories() async {
    AppLogger.instance.i("Fetching gift categories from Firestore");
    try {
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      final snapshot = await firestore.collection('categories').get();
      // each document contains a field 'name' which is the category name
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return data['name'] as String;
      }).toList();
    } catch (e) {
      AppLogger.instance.e("Error fetching gift categories: $e");
      return [];
    }
  }
}

class GiftModel {
  final String name;
  final String description;
  final String? gifUrl;
  final int points;
  final int price;
  final String? giftImage;
  final GiftType type;
  final bool status;
  final String? category;

  GiftModel({
    required this.name,
    this.gifUrl,
    required this.points,
    required this.price,
    required this.description,
    required this.status,
    required this.giftImage,
    required this.type,
    this.category,
  });

  factory GiftModel.fromJson(Map<String, dynamic> json) {
    // Support both boolean and string-based status; default to true if missing
    final dynamic statusRaw = json['status'];
    final bool computedStatus = statusRaw == null
        ? true
        : (statusRaw is bool)
            ? statusRaw
            : statusRaw.toString().toLowerCase() == 'active';

    return GiftModel(
      name: json['name'],
      category: json['category'],
      gifUrl: json['gifUrl'],
      points: int.parse(json['rewardPoints'].toString()),
      price: int.parse(json['costPoints'].toString()),
      description: json['description'],
      // Use the canonical key 'gifImageUrl' if present; fall back to 'giftImage'
      giftImage: json['gifImageUrl'] ?? json['giftImage'],
      type: giftTypeFromString(json['type'] ?? ''),
      status: computedStatus,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'gifUrl': gifUrl,
      'rewardPoints': points,
      'costPoints': price,
      'description': description,
      'status': status,
      // Write the canonical key used in Firestore
      'gifImageUrl': giftImage,
      'type': giftTypeToString(type),
      'category': category,
    };
  }
}

enum GiftType {
  img,
  gif,
}

String giftTypeToString(GiftType type) {
  switch (type) {
    case GiftType.img:
      return "img";
    case GiftType.gif:
      return "gif";
  }
}

GiftType giftTypeFromString(String type) {
  switch (type.toLowerCase()) {
    case "img":
      return GiftType.img;
    case "gif":
    case "img/gif": // backward compatibility
      return GiftType.gif;
    default:
      return GiftType.img; // Default to img if unknown
  }
}
