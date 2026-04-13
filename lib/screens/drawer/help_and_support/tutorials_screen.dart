import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/help_and_support/model/tutorial_model.dart';
import 'package:chattik/screens/drawer/help_and_support/service/help_and_support_service.dart';
import 'package:chattik/screens/drawer/help_and_support/widget/pdf_tutorial_viewer.dart';
import 'package:chattik/screens/drawer/help_and_support/widget/tutorials_tile_builder.dart';
import 'package:chattik/screens/drawer/help_and_support/widget/video_tutorial_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TutorialsScreen extends StatefulWidget {
  const TutorialsScreen({super.key});

  @override
  State<TutorialsScreen> createState() => _TutorialsScreenState();
}

class _TutorialsScreenState extends State<TutorialsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<TutorialModel>> _tutorialsFuture;
  List<TutorialModel> _tutorials = [];
  List<TutorialModel> _filteredTutorials = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTutorials();
    _searchController.addListener(_filterTutorials);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTutorials() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final tutorials = await HelpAndSupportService().fetchTutorials();
      // fetch current user's reactions for these tutorials so UI can reflect selected state
      final ids =
          tutorials.map((t) => t.id).where((id) => id.isNotEmpty).toList();
      if (ids.isNotEmpty) {
        final reactions =
            await HelpAndSupportService().fetchUserReactionsForTutorials(ids);
        for (final t in tutorials) {
          if (reactions.containsKey(t.id)) {
            t.userReaction = reactions[t.id] ?? '';
          }
        }
      }
      setState(() {
        _tutorials = tutorials;
        _filteredTutorials = tutorials;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.failedToLoadTutorials);
    }
  }

  void _filterTutorials() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredTutorials = _tutorials;
      } else {
        _filteredTutorials = _tutorials
            .where((tutorial) =>
                tutorial.title.toLowerCase().contains(query) ||
                tutorial.description.toLowerCase().contains(query) ||
                tutorial.type.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  void _openTutorial(TutorialModel tutorial) {
    if (tutorial.url.isEmpty) {
      CustomSnackBar(context).show(
          message:
              AppLocalizations.of(context)!.thisTutorialHasNoContentAvailable);
      return;
    }

    final type = tutorial.type.toLowerCase();
    if (type == 'video') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoTutorialViewer(
            title: tutorial.title,
            videoUrl: tutorial.url,
          ),
        ),
      );
    } else if (type == 'pdf') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PdfTutorialViewer(
            title: tutorial.title,
            pdfUrl: tutorial.url,
          ),
        ),
      );
    } else {
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.unsupportedTutorialType);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(AppLocalizations.of(context)!.tutorials,
            style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
        leading: CustomBackButton(),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),
            CustomFormField(
              hintText: AppLocalizations.of(context)!.search,
              showSuffixIcon: true,
              controller: _searchController,
            ),
            SizedBox(height: 14.h),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _filteredTutorials.isEmpty
                      ? Center(
                          child: Text(
                            _searchController.text.isNotEmpty
                                ? AppLocalizations.of(context)!
                                    .noTutorialsMatchYourSearch
                                : AppLocalizations.of(context)!
                                    .noTutorialsAvailable,
                            style: textTheme.bodyMedium,
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadTutorials,
                          child: ListView.builder(
                            itemCount: _filteredTutorials.length,
                            itemBuilder: (context, index) {
                              final tutorial = _filteredTutorials[index];
                              return TutorialsTileBuilder(
                                tutorial: tutorial,
                                onTap: () => _openTutorial(tutorial),
                              );
                            },
                          ),
                        ),
            )
          ],
        ),
      ),
    );
  }
}
