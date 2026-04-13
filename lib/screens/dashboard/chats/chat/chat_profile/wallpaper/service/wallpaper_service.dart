import 'dart:io';

import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../../../auth/service/auth_service.dart';

class WallpaperService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final _authService = AuthService();

  /// Upload wallpaper to Firebase Storage and return download URL
  Future<String?> uploadWallpaper(File imageFile) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null) return null;

      final fileName = 'wallpaper_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child('user_wallpapers/${user!.uid}/$fileName');

      await ref.putFile(imageFile);

      final downloadUrl = await ref.getDownloadURL();

      // Save to recent wallpapers
      await _saveToRecentWallpapers(downloadUrl);

      return downloadUrl;
    } catch (e) {
      print('Error uploading wallpaper: $e');
      return null;
    }
  }

  /// Save wallpaper URL to user's recent wallpapers list
  Future<void> _saveToRecentWallpapers(String wallpaperUrl) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null) return;

      final recentWallpapersRef =
          _realTimeDb.ref('users/${user!.uid}/recentWallpapers');

      // Get current recent wallpapers
      final snapshot = await recentWallpapersRef.get();
      List<String> recentWallpapers = [];

      if (snapshot.exists) {
        final data = snapshot.value as List<dynamic>?;
        if (data != null) {
          // Convert to growable list to allow modifications
          recentWallpapers = data.cast<String>().toList();
        }
      }

      // Remove the wallpaper if it already exists to avoid duplicates
      recentWallpapers.remove(wallpaperUrl);

      // Add new wallpaper to the beginning of the list
      recentWallpapers.insert(0, wallpaperUrl);

      // Keep only the last 10 wallpapers
      if (recentWallpapers.length > 10) {
        recentWallpapers = recentWallpapers.take(10).toList();
      }

      // Save back to database
      await recentWallpapersRef.set(recentWallpapers);
    } catch (e) {
      print('Error saving to recent wallpapers: $e');
    }
  }

  /// Get user's recent wallpapers
  Future<List<String>> getRecentWallpapers() async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null) return [];

      final recentWallpapersRef =
          _realTimeDb.ref('users/${user!.uid}/recentWallpapers');
      final snapshot = await recentWallpapersRef.get();

      if (snapshot.exists) {
        final data = snapshot.value as List<dynamic>?;
        if (data != null) {
          // Convert to growable list to ensure compatibility
          return data.cast<String>().toList();
        }
      }

      return [];
    } catch (e) {
      print('Error getting recent wallpapers: $e');
      return [];
    }
  }

  /// Delete a wallpaper from Firebase Storage and recent list
  Future<void> deleteWallpaper(String wallpaperUrl) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null) return;

      // Delete from Firebase Storage
      final ref = _storage.refFromURL(wallpaperUrl);
      await ref.delete();

      // Remove from recent wallpapers
      final recentWallpapersRef =
          _realTimeDb.ref('users/${user!.uid}/recentWallpapers');
      final snapshot = await recentWallpapersRef.get();

      if (snapshot.exists) {
        final data = snapshot.value as List<dynamic>?;
        if (data != null) {
          // Convert to growable list to allow removal operations
          List<String> recentWallpapers = data.cast<String>().toList();
          recentWallpapers.remove(wallpaperUrl);
          await recentWallpapersRef.set(recentWallpapers);
        }
      }
    } catch (e) {
      print('Error deleting wallpaper: $e');
    }
  }

  // Get the default wallpapers URL from Firebase Storage
  Future<List<String>> getDefaultWallpapers() async {
    try {
      final ref = _storage.ref().child('defaultWallpapers');
      final listResult = await ref.listAll();

      List<String> wallpaperUrls = [];
      for (var item in listResult.items) {
        final url = await item.getDownloadURL();
        wallpaperUrls.add(url);
      }

      return wallpaperUrls;
    } catch (e) {
      print('Error getting default wallpapers: $e');
      return [];
    }
  }
}
