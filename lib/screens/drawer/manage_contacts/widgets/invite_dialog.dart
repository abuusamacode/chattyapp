// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// import '../../../../global_widgets/dialog_box/custom_dialog_box.dart';
// class InviteDialog{
//  final BuildContext context;
//  InviteDialog(this.context);

// void show(){
//   final colorScheme = Theme.of(context).colorScheme;
//   final textTheme = Theme.of(context).textTheme;
//   CustomDialogBox(context).show(
//       height: 235,
//       title: "Chattick Invite", child: Column(
//       children: [
//         Container(
//           padding: EdgeInsets.symmetric(horizontal: 15.w,
//               vertical: 15.h),
//           decoration: BoxDecoration(
//               color: colorScheme.secondaryContainer,
//               borderRadius:  BorderRadius.circular(10.r)
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text("Chattik?Invite=ref23232323",style: textTheme.bodyMedium?.copyWith(
//                   fontSize: 14.sp,
//                   color: colorScheme.primary
//               ) ),
//               Icon(Icons.copy, color: colorScheme.secondaryFixed,)
//             ],
//           ),
//         ),
//         SizedBox(height: 15.h,),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceAround,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.email,color: colorScheme.primary,),
//                 SizedBox(width: 10.w,),
//                 Text("Invite By Email",
//                     style: textTheme.bodyMedium?.copyWith(
//                         fontSize: 14.sp,
//                         color: colorScheme.primary
//                     ))
//               ],
//             ),
//             Row(
//               children: [
//                 Icon(Icons.sms,color: colorScheme.primary,),
//                 SizedBox(width: 10.w,),
//                 Text("Invite By SMS",
//                     style: textTheme.bodyMedium?.copyWith(
//                         fontSize: 14.sp,
//                         color: colorScheme.primary
//                     ))
//               ],
//             )
//           ],
//         )
//       ]
//   ));
// }
// }

// // import 'package:flutter/material.dart';
// // import 'package:flutter_screenutil/flutter_screenutil.dart';
// // import '../../../../global_widgets/buttons/small_filled_button.dart';
// // import '../../../../global_widgets/form_field/custom_form_field.dart';
// // import '../../../../app_data/resources/resource.dart';
// // class InviteContactTile extends StatelessWidget {
// //   const InviteContactTile({super.key});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final colorScheme = Theme.of(context).colorScheme;
// //     final textTheme = Theme.of(context).textTheme;
// //     return Container(
// //       padding: EdgeInsets.symmetric(
// //           vertical: 15.h,
// //           horizontal: 15.w),
// //       decoration: R.decorations.getContainerBoxDecoration(
// //         buildContext: context,
// //           color: colorScheme.surface,
// //           radius: 10.r
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Image.asset(R.images.inviteProfile, height: 48.h, width: 48.w,)
// //               ,SizedBox(width: 10.w,),
// //               Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Text("Contact B",style: textTheme.bodyMedium?.copyWith(
// //                     fontSize: 16.sp,
// //                   ),),
// //                   Text("+1 405 342 3432",style: textTheme.bodySmall?.copyWith(
// //                     fontSize: 12.sp,
// //                   ),),
// //                 ],
// //               )
// //             ],
// //           ),
// //           SizedBox(height: 9.h,),
// //           CustomFormField(
// //               maxLine: 2,
// //               hintText: 'Message (Optional)'),
// //           SizedBox(height: 10.h,),
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.end,
// //             children: [
// //               SmallFilledButton(
// //                   verticalPadding: 3,
// //                   horizontalPadding: 14,
// //                   text: "Send Contact Request")
// //             ],
// //           )
// //         ],
// //       ),
// //     );
// //   }
// // }
