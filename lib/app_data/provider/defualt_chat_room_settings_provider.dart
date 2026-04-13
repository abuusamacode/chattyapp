import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/default_chat_room_settings_model.dart';
import '../service/defualt_settings/default_chat_setting_service.dart';


class DefaultChatRoomSettingsNotifier extends StateNotifier<DefaultChatRoomSettingsModel?> {
  DefaultChatRoomSettingsNotifier() : super(null);

  final DefaultChatSettingsService _appDataService = DefaultChatSettingsService();

  Future<void> fetchDefaultChatSettings() async {
    final settings = await _appDataService.fetchDefaultChatSettings();
    state = settings;
  }
}

final defaultChatRoomSettingsProvider = StateNotifierProvider<DefaultChatRoomSettingsNotifier, DefaultChatRoomSettingsModel?>(
      (ref) => DefaultChatRoomSettingsNotifier(),
);
