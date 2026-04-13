// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// class BottomCallRow extends StatelessWidget {
//   final bool isVideo;
//   final bool isIncoming;
//   final bool isMuted;
//   final bool isSpeakerOn;
//   final bool isCameraOn;
//   final bool isFrontCamera;
//   final VoidCallback? onMuteToggle;
//   final VoidCallback? onSpeakerToggle;
//   final VoidCallback? onCameraToggle;
//   final VoidCallback? onCameraSwitch;
//   final VoidCallback? onAnswerCall;
//   final VoidCallback? onDeclineCall;
//   final VoidCallback? onEndCall;

//   const BottomCallRow({
//     super.key,
//     this.isVideo = false,
//     this.isIncoming = false,
//     this.isMuted = false,
//     this.isSpeakerOn = false,
//     this.isCameraOn = true,
//     this.isFrontCamera = true,
//     this.onMuteToggle,
//     this.onSpeakerToggle,
//     this.onCameraToggle,
//     this.onCameraSwitch,
//     this.onAnswerCall,
//     this.onDeclineCall,
//     this.onEndCall,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;

//     // Show incoming call controls only if there's an answer callback available
//     // Once answered, onAnswerCall will be null and we'll show active controls
//     if (isIncoming && onAnswerCall != null) {
//       // Incoming call controls
//       return Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           // Decline button
//           _buildCallButton(
//             icon: Icons.call_end,
//             selected: false,
//             endCall: true,
//             onPressed: onDeclineCall,
//             colorScheme: colorScheme,
//           ),
//           // Answer button
//           _buildCallButton(
//             icon: Icons.call,
//             selected: true,
//             endCall: false,
//             onPressed: onAnswerCall,
//             colorScheme: colorScheme,
//           ),
//         ],
//       );
//     }

//     // Active call controls (shown after answering or for outgoing calls)
//     List<Widget> controls = [];

//     if (isVideo) {
//       // Video call controls
//       controls.addAll([
//         _buildCallButton(
//           icon: isCameraOn ? Icons.videocam : Icons.videocam_off,
//           selected: isCameraOn,
//           endCall: false,
//           onPressed: onCameraToggle,
//           colorScheme: colorScheme,
//         ),
//         _buildCallButton(
//           icon: Icons.flip_camera_ios,
//           selected: false,
//           endCall: false,
//           onPressed: onCameraSwitch,
//           colorScheme: colorScheme,
//         ),
//       ]);
//     } else {
//       // Voice call controls
//       controls.add(
//         _buildCallButton(
//           icon: isSpeakerOn ? Icons.volume_up : Icons.volume_down,
//           selected: isSpeakerOn,
//           endCall: false,
//           onPressed: onSpeakerToggle,
//           colorScheme: colorScheme,
//         ),
//       );
//     }

//     // Common controls for both video and voice
//     controls.addAll([
//       _buildCallButton(
//         icon: isMuted ? Icons.mic_off : Icons.mic,
//         selected: !isMuted,
//         endCall: false,
//         onPressed: onMuteToggle,
//         colorScheme: colorScheme,
//       ),
//       _buildCallButton(
//         icon: Icons.call_end,
//         selected: false,
//         endCall: true,
//         onPressed: onEndCall,
//         colorScheme: colorScheme,
//       ),
//     ]);

//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//       children: controls,
//     );
//   }

//   Widget _buildCallButton({
//     required IconData icon,
//     required bool selected,
//     required bool endCall,
//     required VoidCallback? onPressed,
//     required ColorScheme colorScheme,
//   }) {
//     return GestureDetector(
//       onTap: onPressed,
//       child: Container(
//         height: 60.h,
//         width: 60.w,
//         decoration: BoxDecoration(
//           color: endCall
//               ? colorScheme.error
//               : selected
//                   ? colorScheme.primary
//                   : colorScheme.surface,
//           shape: BoxShape.circle,
//           border: Border.all(
//             color: endCall
//                 ? Colors.transparent
//                 : selected
//                     ? colorScheme.primary
//                     : colorScheme.outline,
//           ),
//         ),
//         child: Center(
//           child: Icon(
//             icon,
//             color: endCall
//                 ? colorScheme.onError
//                 : selected
//                     ? colorScheme.onPrimary
//                     : colorScheme.onSurface,
//             size: 24.sp,
//           ),
//         ),
//       ),
//     );
//   }
// }
