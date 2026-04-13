import 'dart:io';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class MediaPreviewScreen extends StatefulWidget {
  final String name;
  final String timestamp;
  final String media;
  final String type;

  const MediaPreviewScreen(
      {super.key,
      required this.name,
      required this.timestamp,
      required this.media,
      required this.type});

  @override
  State<MediaPreviewScreen> createState() => _MediaPreviewScreenState();
}

class _MediaPreviewScreenState extends State<MediaPreviewScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isVideo = false;
  bool _isVideoInitializing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.type == 'video') {
        _isVideo = true;
        _initializeVideo(widget.media);
      }
    });
  }

  void _initializeVideo(String path) async {
    setState(() => _isVideoInitializing = true);
    _videoPlayerController = VideoPlayerController.file(File(path));
    await _videoPlayerController!.initialize();
    _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: true,
        allowPlaybackSpeedChanging: false);

    setState(() => _isVideoInitializing = false);
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: CustomBackButton(),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.name,
              style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
            ),
            Text(
              widget.timestamp,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: colorScheme.tertiaryFixed,
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: _isVideo
            ? _isVideoInitializing
                ? CircularProgressIndicator(color: colorScheme.primary)
                : Chewie(controller: _chewieController!)
            : Image.file(
                File(widget.media),
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
              ),
      ),
    );
  }
}
