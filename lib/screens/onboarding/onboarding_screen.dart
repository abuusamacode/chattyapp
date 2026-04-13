import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'model/onboarding_model.dart';
import 'provider/onboarding_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  DateTime? _onboardingStartTime;
  YoutubePlayerController? _youtubeController;
  String? _currentVideoId;
  bool _isControllerDisposed = false;

  @override
  void initState() {
    super.initState();
    _onboardingStartTime = DateTime.now();
  }

  @override
  void dispose() {
    _pageController.dispose();
    // Clean up video resources
    _disposeVideoController();
    super.dispose();
  }

  /// Dispose of current video controller
  void _disposeVideoController() {
    if (_youtubeController != null && !_isControllerDisposed) {
      _youtubeController!.dispose();
      _isControllerDisposed = true;
    }
    _youtubeController = null;
    _currentVideoId = null;
  }

  /// Extract YouTube video ID from various URL formats
  String? _extractYoutubeVideoId(String url) {
    return YoutubePlayer.convertUrlToId(url);
  }

  /// Initialize YouTube player controller for a specific video URL
  void _initializeYoutubeController(String videoUrl) {
    if (!mounted) return;

    // Extract video ID from URL
    final videoId = _extractYoutubeVideoId(videoUrl);

    debugPrint('YouTube URL: $videoUrl');
    debugPrint('Extracted Video ID: $videoId');

    if (videoId == null || videoId.isEmpty) {
      debugPrint('Could not extract YouTube video ID from URL: $videoUrl');
      return;
    }

    // Skip if same video is already loaded
    if (_currentVideoId == videoId &&
        _youtubeController != null &&
        !_isControllerDisposed) {
      debugPrint('Same video already loaded, skipping initialization');
      return;
    }

    // Dispose previous controller safely
    _disposeVideoController();

    // Create new controller
    _youtubeController = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        showLiveFullscreenButton: false,
        autoPlay: false,
        mute: false,
        loop: true,
        disableDragSeek: false,
        enableCaption: true,
        hideControls: false,
        hideThumbnail: false,
        forceHD: false,
        controlsVisibleAtStart: false,
      ),
    );

    _currentVideoId = videoId;
    _isControllerDisposed = false;

    debugPrint('YouTube controller initialized with video ID: $videoId');

    if (mounted) {
      setState(() {});
    }
  }

  void _trackStepViewed(int stepNumber, List<OnboardingModel> items) {
    if (stepNumber >= 0 && stepNumber < items.length) {
      final userId = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
      AnalyticsIntegrationHelper.trackTutorialStepViewed(
        tutorialId: 'app_onboarding',
        stepNumber: stepNumber,
        stepName: items[stepNumber].title,
        totalSteps: items.length,
        userId: userId,
        previousStep: stepNumber > 0 ? stepNumber - 1 : null,
      );
    }
  }

  void _trackAbandonment(List<OnboardingModel> items) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
    final timeSpent = _onboardingStartTime != null
        ? DateTime.now().difference(_onboardingStartTime!).inSeconds
        : 0;

    AnalyticsIntegrationHelper.trackTutorialAbandoned(
      tutorialId: 'app_onboarding',
      lastStep: _currentPage,
      totalSteps: items.length,
      userId: userId,
      timeSpentSeconds: timeSpent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final onboardingDataAsync = ref.watch(onboardingDataProvider);

    return Scaffold(
      body: SafeArea(
        child: onboardingDataAsync.when(
          data: (items) {
            // Track first step view when data is loaded
            if (_currentPage == 0 && items.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _trackStepViewed(0, items);
              });
            }

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  Expanded(
                    child: PageView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      controller: _pageController,
                      onPageChanged: (int page) {
                        setState(() {
                          _currentPage = page;
                        });
                        // Track step view when user swipes to a new page
                        _trackStepViewed(page, items);
                        // Initialize video for the new page if it has a video
                        if (items[page].videoUrl != null &&
                            items[page].videoUrl!.isNotEmpty) {
                          _initializeYoutubeController(items[page].videoUrl!);
                        } else {
                          _disposeVideoController();
                        }
                      },
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        return buildOnboardingPage(context, items[index]);
                      },
                    ),
                  ),
                  buildIndicator(context, items.length),
                  SizedBox(height: 20.h),
                  buildNavigationButtons(context, items.length, items),
                  SizedBox(height: 40.h),
                ],
              ),
            );
          },
          loading: () {
            return const Center(
              child: CircularProgressIndicator(),
            );
          },
          error: (error, stackTrace) {
            // Fallback to hardcoded data in case of error
            final fallbackItems = R.lists.onboardingItems;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  Expanded(
                    child: PageView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      controller: _pageController,
                      onPageChanged: (int page) {
                        setState(() {
                          _currentPage = page;
                        });
                        _trackStepViewed(page, fallbackItems);
                        // Initialize video for the new page if it has a video
                        if (fallbackItems[page].videoUrl != null &&
                            fallbackItems[page].videoUrl!.isNotEmpty) {
                          _initializeYoutubeController(
                              fallbackItems[page].videoUrl!);
                        } else {
                          _disposeVideoController();
                        }
                      },
                      itemCount: fallbackItems.length,
                      itemBuilder: (context, index) {
                        return buildOnboardingPage(
                            context, fallbackItems[index]);
                      },
                    ),
                  ),
                  buildIndicator(context, fallbackItems.length),
                  SizedBox(height: 20.h),
                  buildNavigationButtons(
                      context, fallbackItems.length, fallbackItems),
                  SizedBox(height: 40.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildOnboardingPage(BuildContext context, OnboardingModel item) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 40.h),
          // Display image (centered and contained)
          Container(
            height: 280.h,
            width: double.infinity,
            alignment: Alignment.center,
            child: _buildImageWidget(item.imageUrl, 280.h),
          ),
          SizedBox(height: 40.h),
          Text(
            item.title,
            style: textTheme.titleLarge?.copyWith(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: Text(
              item.description,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16.sp,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Display video if available (YouTube URL)
          if (item.videoUrl != null && item.videoUrl!.isNotEmpty) ...[
            SizedBox(height: 24.h),
            Container(
              width: 0.9.sw,
              height: 200.h,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _buildManagedVideoWidget(item.videoUrl!),
            ),
          ],
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  /// Build image widget that handles both local assets and Firebase URLs
  Widget _buildImageWidget(String imageUrl, double height) {
    // Check if it's a Firebase URL (contains 'firebaseapp' or 'firebasestorage')
    final isFirebaseUrl = imageUrl.contains('firebaseapp') ||
        imageUrl.contains('firebasestorage') ||
        imageUrl.startsWith('http');

    if (isFirebaseUrl) {
      return Image.network(
        imageUrl,
        height: height,
        fit: BoxFit.contain,
        alignment: Alignment.center,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(Icons.image_not_supported,
                size: 48.sp, color: Colors.grey),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
      );
    } else {
      // Load from local assets
      return Image.asset(
        imageUrl,
        height: height,
        fit: BoxFit.contain,
        alignment: Alignment.center,
      );
    }
  }

  /// Build managed video widget using YouTube Player
  Widget _buildManagedVideoWidget(String videoUrl) {
    final videoId = _extractYoutubeVideoId(videoUrl);

    if (videoId == null || videoId.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            SizedBox(height: 8.h),
            Text(
              'Invalid YouTube URL',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    // Initialize controller if not already done or if video ID changed
    if (_youtubeController == null ||
        _isControllerDisposed ||
        _currentVideoId != videoId) {
      // Use a post frame callback to avoid calling setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _initializeYoutubeController(videoUrl);
        }
      });

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 8.h),
            Text(
              'Loading video...',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: YoutubePlayer(
        controller: _youtubeController!,
        bottomActions: [
          CurrentPosition(),
          ProgressBar(isExpanded: true),
          RemainingDuration(),
        ],
        showVideoProgressIndicator: true,
        progressIndicatorColor: Theme.of(context).colorScheme.primary,
        progressColors: ProgressBarColors(
          playedColor: Theme.of(context).colorScheme.primary,
          handleColor: Theme.of(context).colorScheme.primaryContainer,
        ),
        onReady: () {
          debugPrint('YouTube player is ready');
        },
        onEnded: (metaData) {
          // Loop the video when it ends
          if (_youtubeController != null && !_isControllerDisposed) {
            _youtubeController!.seekTo(Duration.zero);
            _youtubeController!.play();
          }
        },
      ),
    );
  }

  Widget buildIndicator(BuildContext context, int itemsLength) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        itemsLength,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          height: 8.h,
          width: _currentPage == index ? 32.w : 8.w,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? colorScheme.primary
                : colorScheme.primary.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    );
  }

  Widget buildNavigationButtons(
    BuildContext context,
    int itemsLength,
    List<OnboardingModel> items,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        TextButton(
          onPressed: () {
            // Track abandonment when user skips onboarding
            _trackAbandonment(items);
            Navigator.pushReplacementNamed(context, AppRoutes.authScreen);
          },
          child: Text(
            AppLocalizations.of(context)!.skip,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 16.sp,
              color: colorScheme.secondary,
            ),
          ),
        ),
        SizedBox(width: 40.w),
        Expanded(
          child: CustomMainButton(
            buttonText: _currentPage == itemsLength - 1
                ? AppLocalizations.of(context)!.getStarted
                : AppLocalizations.of(context)!.next,
            onPressed: () {
              if (_currentPage == itemsLength - 1) {
                Navigator.pushReplacementNamed(context, AppRoutes.authScreen);
              } else {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
          ),
        )
      ],
    );
  }
}
