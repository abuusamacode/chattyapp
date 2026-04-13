import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../service/helper/video_helper.dart';

final videoThumbnailProvider = FutureProvider.family<File?, String>((ref, videoPath) async {
  return await VideoHelper().generateThumbnail(videoPath);
});
