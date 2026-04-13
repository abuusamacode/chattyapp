import 'package:chattik/app_data/model/language_model.dart';
import 'package:chattik/app_data/providers/localization_provider.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Screen for selecting the app language
/// Displays all supported languages dynamically and allows users to change the language
class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentLanguage = ref.watch(currentLanguageProvider);
    final supportedLanguages = ref.watch(supportedLanguagesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          color: colorScheme.tertiary,
        ),
        title: Text(
          AppLocalizations.of(context)!.language,
          style: textTheme.titleLarge?.copyWith(
            color: colorScheme.tertiary,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header section
              Text(
                AppLocalizations.of(context)!.selectLanguage,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                AppLocalizations.of(context)!.languageDescription,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 14.sp,
                ),
              ),
              SizedBox(height: 24.h),

              // Language list
              Expanded(
                child: ListView.separated(
                  itemCount: supportedLanguages.length,
                  separatorBuilder: (context, index) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final language = supportedLanguages[index];
                    final isSelected = language.code == currentLanguage.code;

                    return _LanguageCard(
                      language: language,
                      isSelected: isSelected,
                      onTap: () async {
                        // Change language
                        await ref
                            .read(localizationProvider.notifier)
                            .changeLanguage(language);

                        // Show confirmation snackbar
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${AppLocalizations.of(context)!.languageChangedTo} ${language.name}',
                                style: textTheme.bodyMedium?.copyWith(),
                              ),
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              margin: EdgeInsets.all(16.w),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Individual language card widget
class _LanguageCard extends StatelessWidget {
  final LanguageModel language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
      borderRadius: BorderRadius.circular(16.r),
      elevation: isSelected ? 2 : 0,
      shadowColor: colorScheme.primary.withValues(alpha: 0.2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.outline.withValues(alpha: 0.2),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              // Flag/Icon placeholder (you can replace with actual flag icons)
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primary.withValues(alpha: 0.1)
                      : colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _getLanguageEmoji(language.code),
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 24.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),

              // Language names
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      language.name,
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 16.sp,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      language.nativeName,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),

              // Selection indicator
              if (isSelected)
                Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    color: colorScheme.onPrimary,
                    size: 20.sp,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Get emoji flag for language code
  /// You can replace this with actual flag icons from a package
  String _getLanguageEmoji(String code) {
    switch (code) {
      case 'en':
        return '🇬🇧'; // UK flag
      case 'fr':
        return '🇫🇷'; // France flag
      case 'ur':
        return '🇵🇰'; // Pakistan flag
      default:
        return '🌐'; // Globe icon for unknown
    }
  }
}
