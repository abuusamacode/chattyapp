import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:intl/intl.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../app_data/resources/resource.dart';

class VoiceRecordingTile extends StatefulWidget {
  final String audioPath;
  final VoidCallback? onTapDelete;
  final VoidCallback? onTapSend;

  const VoiceRecordingTile({
    super.key,
    required this.audioPath,
    this.onTapDelete,
    this.onTapSend,
  });

  @override
  State<VoiceRecordingTile> createState() => _VoiceRecordingTileState();
}

class _VoiceRecordingTileState extends State<VoiceRecordingTile> {
  late AudioPlayer _audioPlayer;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  bool _isSeeking = false;
  double _sliderValue = 0.0;
  static const MethodChannel _channel = MethodChannel('com.chattick.app/mic');

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _setup();
  }

  Future<void> _setup() async {
    try {
      // request permissions
      if (Platform.isIOS) {
        final granted = await _channel.invokeMethod<bool>('requestMic');
        if (granted != true) {
          AppLogger.instance.i('Microphone permission not granted');
          return;
        }
      } else {
        await Permission.microphone.request();
        final status = await Permission.microphone.status;
        if (!status.isGranted) {
          AppLogger.instance.i('Microphone permission not granted');
          return;
        }
      }

      await _audioPlayer.setLoopMode(LoopMode.off);

      await _audioPlayer.setFilePath(widget.audioPath);
      _duration = _audioPlayer.duration ?? Duration.zero;

      _audioPlayer.positionStream.listen((pos) {
        if (!mounted || _isSeeking) return;

        setState(() {
          _position = pos;
          _sliderValue = pos.inMilliseconds.toDouble();
        });
      });

      _audioPlayer.playerStateStream.listen((state) async {
        if (!mounted) return;

        setState(() {
          _isPlaying = state.playing;
        });

        // 🔁 Replay when audio completes
        if (state.processingState == ProcessingState.completed) {
          await _audioPlayer.seek(Duration.zero);
          await _audioPlayer.play();
        }
      });
    } catch (e) {
      AppLogger.instance.e("Audio setup error", e);
    }
  }

  String _formatDuration(Duration d) {
    return DateFormat('mm:ss').format(DateTime(0).add(d));
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 280.w,
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outline),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Text(
            _formatDuration(_position),
            style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
          ),
          Slider(
            value: _sliderValue.clamp(0, _duration.inMilliseconds.toDouble()),
            min: 0,
            max: _duration.inMilliseconds.toDouble().clamp(1, double.infinity),
            onChangeStart: (_) {
              setState(() {
                _isSeeking = true;
              });
            },
            onChanged: (value) {
              setState(() {
                _sliderValue = value;
              });
            },
            onChangeEnd: (value) {
              _audioPlayer.seek(Duration(milliseconds: value.toInt()));
              setState(() {
                _isSeeking = false;
              });
            },
            activeColor: colorScheme.primary,
            inactiveColor: colorScheme.outline,
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: widget.onTapDelete,
                child: ImageIcon(
                  AssetImage(R.images.delete),
                  size: 20.sp,
                  color: colorScheme.error,
                ),
              ),
              InkWell(
                onTap: () {
                  _isPlaying ? _audioPlayer.pause() : _audioPlayer.play();
                },
                child: Icon(
                  _isPlaying
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline,
                  size: 30.sp,
                ),
              ),
              Container(
                padding: EdgeInsets.all(7.h),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: InkWell(
                  onTap: widget.onTapSend,
                  child: ImageIcon(
                    AssetImage(R.images.send),
                    size: 20.sp,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
