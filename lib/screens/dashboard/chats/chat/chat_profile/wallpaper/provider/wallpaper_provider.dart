import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../service/wallpaper_service.dart';

// Provider for default wallpapers
final defaultWallpapersProvider = FutureProvider<List<String>>((ref) async {
  final wallpaperService = WallpaperService();
  return await wallpaperService.getDefaultWallpapers();
});

// Provider for recent wallpapers
final recentWallpapersProvider = FutureProvider<List<String>>((ref) async {
  final wallpaperService = WallpaperService();
  return await wallpaperService.getRecentWallpapers();
});

// State notifier for managing wallpaper selection state
class WallpaperSelectionNotifier extends StateNotifier<String?> {
  WallpaperSelectionNotifier(super.initialWallpaper);

  void selectWallpaper(String? wallpaperUrl) {
    state = wallpaperUrl;
  }

  void clearSelection() {
    state = null;
  }
}

// Provider for wallpaper selection state
final wallpaperSelectionProvider =
    StateNotifierProvider.family<WallpaperSelectionNotifier, String?, String?>(
        (ref, initialWallpaper) {
  return WallpaperSelectionNotifier(initialWallpaper);
});
