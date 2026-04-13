// Provider for gift categories
import 'package:chattik/screens/dashboard/chats/chat/gifts/service/gift_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final giftCategoriesProvider = FutureProvider<List<String>>((ref) async {
  final giftService = GiftService();
  final categories = await giftService.fetchGiftCategories();
  return categories;
});
