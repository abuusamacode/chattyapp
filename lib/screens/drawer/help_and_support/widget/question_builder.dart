import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app_data/resources/resource.dart';
import '../model/faq_model.dart';
import '../service/help_and_support_service.dart';

class QuestionBuilder extends StatefulWidget {
  final FaqModel faq;
  const QuestionBuilder({super.key, required this.faq});

  @override
  State<QuestionBuilder> createState() => _QuestionBuilderState();
}

class _QuestionBuilderState extends State<QuestionBuilder> {
  bool _expanded = false;
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration:
          R.decorations.getContainerBoxDecoration(buildContext: context),
      padding: EdgeInsets.only(
          left: 10.w, top: 16.h, bottom: !_expanded ? 16.h : 7.h, right: 10.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.faq.question,
                  style: textTheme.bodyLarge?.copyWith(
                    fontSize: 14.sp,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    _expanded = !_expanded;
                  });
                },
                child: !_expanded ? Icon(Icons.add) : Icon(Icons.remove),
              ),
            ],
          ),
          if (_expanded) ...[
            SizedBox(height: 5.h),
            Text(
              widget.faq.answer,
              textAlign: TextAlign.left,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: colorScheme.tertiaryFixed,
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Like button
                Row(
                  children: [
                    IconButton(
                      onPressed: () async {
                        try {
                          final prev = widget.faq.userReaction;
                          await HelpAndSupportService()
                              .reactToFaq(widget.faq.id, 'like');
                          setState(() {
                            if (prev == 'like') {
                              widget.faq.userReaction = '';
                              widget.faq.likes = (widget.faq.likes - 1)
                                  .clamp(0, widget.faq.likes);
                            } else {
                              if (prev == 'dislike') {
                                widget.faq.dislikes = (widget.faq.dislikes - 1)
                                    .clamp(0, widget.faq.dislikes);
                              }
                              widget.faq.likes++;
                              widget.faq.userReaction = 'like';
                            }
                          });
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to react')));
                        }
                      },
                      icon: Icon(
                        Icons.thumb_up,
                        color: widget.faq.userReaction == 'like'
                            ? colorScheme.primary
                            : null,
                      ),
                    ),
                    Text('${widget.faq.likes}'),
                  ],
                ),
                SizedBox(width: 8.w),
                // Dislike button
                Row(
                  children: [
                    IconButton(
                      onPressed: () async {
                        try {
                          final prev = widget.faq.userReaction;
                          await HelpAndSupportService()
                              .reactToFaq(widget.faq.id, 'dislike');
                          setState(() {
                            if (prev == 'dislike') {
                              widget.faq.userReaction = '';
                              widget.faq.dislikes = (widget.faq.dislikes - 1)
                                  .clamp(0, widget.faq.dislikes);
                            } else {
                              if (prev == 'like') {
                                widget.faq.likes = (widget.faq.likes - 1)
                                    .clamp(0, widget.faq.likes);
                              }
                              widget.faq.dislikes++;
                              widget.faq.userReaction = 'dislike';
                            }
                          });
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to react')));
                        }
                      },
                      icon: Icon(
                        Icons.thumb_down,
                        color: widget.faq.userReaction == 'dislike'
                            ? colorScheme.error
                            : null,
                      ),
                    ),
                    Text('${widget.faq.dislikes}'),
                  ],
                ),
              ],
            )
          ]
        ],
      ),
    );
  }
}
