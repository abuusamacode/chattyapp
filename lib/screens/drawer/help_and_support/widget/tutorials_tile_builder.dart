import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app_data/resources/resource.dart';
import '../../help_and_support/model/tutorial_model.dart';
import '../../help_and_support/service/help_and_support_service.dart';

class TutorialsTileBuilder extends StatefulWidget {
  final TutorialModel tutorial;
  final Function()? onTap;

  const TutorialsTileBuilder({
    super.key,
    required this.tutorial,
    this.onTap,
  });

  @override
  State<TutorialsTileBuilder> createState() => _TutorialsTileBuilderState();
}

class _TutorialsTileBuilderState extends State<TutorialsTileBuilder> {
  Widget _getTypeIcon() {
    if (widget.tutorial.type.toLowerCase() == 'video') {
      return Icon(
        Icons.play_circle_outline,
        size: 20.sp,
      );
    } else if (widget.tutorial.type.toLowerCase() == 'pdf') {
      return Icon(
        Icons.picture_as_pdf,
        size: 20.sp,
      );
    } else {
      return Icon(
        Icons.article_outlined,
        size: 20.sp,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration:
            R.decorations.getContainerBoxDecoration(buildContext: context),
        padding: EdgeInsets.symmetric(
          horizontal: 10.w,
          vertical: 20.h,
        ),
        child: Row(
          children: [
            _getTypeIcon(),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.tutorial.title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 16.sp,
                        ),
                  ),
                  if (widget.tutorial.description.isNotEmpty)
                    Text(
                      widget.tutorial.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.sp,
                            color: colorScheme.tertiaryFixed,
                          ),
                    ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Like / dislike buttons
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        try {
                          final prev = widget.tutorial.userReaction;
                          await HelpAndSupportService()
                              .reactToTutorial(widget.tutorial.id, 'like');
                          setState(() {
                            if (prev == 'like') {
                              widget.tutorial.userReaction = '';
                              widget.tutorial.likes =
                                  (widget.tutorial.likes - 1)
                                      .clamp(0, widget.tutorial.likes);
                            } else {
                              if (prev == 'dislike') {
                                widget.tutorial.dislikes =
                                    (widget.tutorial.dislikes - 1)
                                        .clamp(0, widget.tutorial.dislikes);
                              }
                              widget.tutorial.likes++;
                              widget.tutorial.userReaction = 'like';
                            }
                          });
                        } catch (e) {}
                      },
                      child: Icon(
                        Icons.thumb_up,
                        size: 20.sp,
                        color: widget.tutorial.userReaction == 'like'
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text('${widget.tutorial.likes}'),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: () async {
                        try {
                          final prev = widget.tutorial.userReaction;
                          await HelpAndSupportService()
                              .reactToTutorial(widget.tutorial.id, 'dislike');
                          setState(() {
                            if (prev == 'dislike') {
                              widget.tutorial.userReaction = '';
                              widget.tutorial.dislikes =
                                  (widget.tutorial.dislikes - 1)
                                      .clamp(0, widget.tutorial.dislikes);
                            } else {
                              if (prev == 'like') {
                                widget.tutorial.likes =
                                    (widget.tutorial.likes - 1)
                                        .clamp(0, widget.tutorial.likes);
                              }
                              widget.tutorial.dislikes++;
                              widget.tutorial.userReaction = 'dislike';
                            }
                          });
                        } catch (e) {}
                      },
                      child: Icon(
                        Icons.thumb_down,
                        size: 20.sp,
                        color: widget.tutorial.userReaction == 'dislike'
                            ? Theme.of(context).colorScheme.error
                            : null,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text('${widget.tutorial.dislikes}'),
                  ],
                ),
                SizedBox(height: 6.h),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 20.sp,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
