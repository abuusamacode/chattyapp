import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/help_and_support/model/faq_model.dart';
import 'package:chattik/screens/drawer/help_and_support/service/help_and_support_service.dart';
import 'package:chattik/screens/drawer/help_and_support/widget/question_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../global_widgets/form_field/custom_form_field.dart';

class FAQsScreen extends StatefulWidget {
  const FAQsScreen({super.key});

  @override
  State<FAQsScreen> createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> {
  bool _isLoading = true;
  List<FaqModel> _faqs = [];

  @override
  void initState() {
    super.initState();
    _loadFaqs();
  }

  Future<void> _loadFaqs() async {
    setState(() => _isLoading = true);
    try {
      final faqs = await HelpAndSupportService().fetchFaqs();
      // fetch reactions for current user
      final ids = faqs.map((f) => f.id).where((id) => id.isNotEmpty).toList();
      if (ids.isNotEmpty) {
        final reactions =
            await HelpAndSupportService().fetchUserReactionsForFaqs(ids);
        for (final f in faqs) {
          if (reactions.containsKey(f.id)) {
            f.userReaction = reactions[f.id] ?? '';
          }
        }
      }

      setState(() {
        _faqs = faqs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Group FAQs by category
    final Map<String, List<FaqModel>> groupedFaqs = {};
    for (var faq in _faqs) {
      if (!groupedFaqs.containsKey(faq.category)) {
        groupedFaqs[faq.category] = [];
      }
      groupedFaqs[faq.category]!.add(faq);
    }

    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.faqs,
          style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            SizedBox(height: 40.h),
            Text(
              AppLocalizations.of(context)!.frequentlyAskedQuestions,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp),
            ),
            SizedBox(height: 16.h),
            CustomFormField(
              hintText: AppLocalizations.of(context)!.search,
              showSuffixIcon: true,
              controller: TextEditingController(),
            ),
            SizedBox(height: 14.h),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _faqs.isEmpty
                      ? Center(
                          child:
                              Text(AppLocalizations.of(context)!.noFaqsFound))
                      : SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Build sections for each category
                              ...groupedFaqs.entries.map((entry) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.key,
                                      style: textTheme.bodyLarge
                                          ?.copyWith(fontSize: 18.sp),
                                    ),
                                    SizedBox(height: 10.h),
                                    Column(
                                      children: entry.value.map((faq) {
                                        return QuestionBuilder(faq: faq);
                                      }).toList(),
                                    ),
                                    SizedBox(height: 20.h),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
