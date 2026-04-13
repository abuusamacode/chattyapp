import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

import '../../../../global_widgets/buttons/custom_back_button.dart';

class VideoTutorialViewer extends StatefulWidget {
  final String title;
  final String videoUrl;

  const VideoTutorialViewer({
    super.key,
    required this.title,
    required this.videoUrl,
  });

  @override
  State<VideoTutorialViewer> createState() => _VideoTutorialViewerState();
}

class _VideoTutorialViewerState extends State<VideoTutorialViewer> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isInitializing = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _videoPlayerController =
          VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController,
          autoPlay: true,
          looping: false,
          allowFullScreen: true,
          aspectRatio: _videoPlayerController.value.aspectRatio,
          errorBuilder: (context, errorMessage) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error,
                      color: Theme.of(context).colorScheme.error, size: 42),
                  SizedBox(height: 16.h),
                  Text(
                    AppLocalizations.of(context)!.errorLoadingVideo,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    errorMessage,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          });

      setState(() {
        _isInitializing = false;
      });
    } catch (e) {
      setState(() {
        _isInitializing = false;
        _hasError = true;
      });
      print('Error initializing video player: $e');
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: CustomBackButton(),
        title: Text(
          widget.title,
          style: textTheme.bodyLarge
              ?.copyWith(fontSize: 18.sp, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _isInitializing
          ? Center(child: CircularProgressIndicator(color: colorScheme.primary))
          : _hasError
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          color: colorScheme.error, size: 64.sp),
                      SizedBox(height: 16.h),
                      Text(
                        AppLocalizations.of(context)!.failedToLoadVideo,
                        style:
                            textTheme.bodyMedium?.copyWith(color: Colors.white),
                      ),
                      SizedBox(height: 24.h),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isInitializing = true;
                            _hasError = false;
                          });
                          _initializePlayer();
                        },
                        child: Text(AppLocalizations.of(context)!.retry),
                      ),
                    ],
                  ),
                )
              : SafeArea(
                  child: Center(
                    child: Chewie(controller: _chewieController!),
                  ),
                ),
    );
  }
}
