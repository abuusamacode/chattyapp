import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../global_widgets/popup_menu/custom_popup_menu.dart';
import '../../../themes/provider/theme_provider.dart';

class ThemeChangeScreen extends ConsumerStatefulWidget {
  const ThemeChangeScreen({super.key});

  @override
  ConsumerState<ThemeChangeScreen> createState() => _ThemeChangeScreenState();
}

class _ThemeChangeScreenState extends ConsumerState<ThemeChangeScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = theme.colorScheme;

    // Watch the theme provider to ensure UI updates when theme mode changes
    ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const CustomBackButton(),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.themes,
          style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 40.h),

            // Theme Mode Section
            Text(
              AppLocalizations.of(context)!.themeMode,
              style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
            ),
            SizedBox(height: 16.h),

            // Radio buttons for theme mode
            _buildRadioOption(
              title: AppLocalizations.of(context)!.systemDefault,
              subtitle: AppLocalizations.of(context)!.followSystemTheme,
              value: AppThemeMode.system,
              groupValue: themeNotifier.currentThemeMode,
              onChanged: (value) async {
                if (value != null) {
                  await themeNotifier.setThemeMode(value);
                  // Force rebuild to update radio button selection
                  setState(() {});
                }
              },
              colorScheme: colorScheme,
              textTheme: textTheme,
            ),

            _buildRadioOption(
              title: 'Light',
              subtitle: AppLocalizations.of(context)!.lightTheme,
              value: AppThemeMode.light,
              groupValue: themeNotifier.currentThemeMode,
              onChanged: (value) async {
                if (value != null) {
                  await themeNotifier.setThemeMode(value);
                  // Force rebuild to update radio button selection
                  setState(() {});
                }
              },
              colorScheme: colorScheme,
              textTheme: textTheme,
            ),

            _buildRadioOption(
              title: 'Dark',
              subtitle: AppLocalizations.of(context)!.darkTheme,
              value: AppThemeMode.dark,
              groupValue: themeNotifier.currentThemeMode,
              onChanged: (value) async {
                if (value != null) {
                  await themeNotifier.setThemeMode(value);
                  // Force rebuild to update radio button selection
                  setState(() {});
                }
              },
              colorScheme: colorScheme,
              textTheme: textTheme,
            ),

            SizedBox(height: 32.h),

            // Color Scheme Section
            Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.colorScheme,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
                ),
                const Spacer(),
                CustomPopupMenu(
                  icon: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.w),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(
                        color: colorScheme.outline,
                        width: 1.w,
                      ),
                    ),
                    child: Center(
                      child: Row(
                        children: [
                          Text(
                            themeNotifier.getCurrentColorSchemeName(),
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 14.sp,
                              color: colorScheme.tertiaryFixed,
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Icon(
                            Icons.expand_more,
                            size: 20.sp,
                            color: colorScheme.tertiaryFixed,
                          ),
                        ],
                      ),
                    ),
                  ),
                  onSelected: (value) async {
                    await themeNotifier.setColorSchemeFromString(value);
                  },
                  choices: themeNotifier.getColorSchemes(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioOption<T>({
    required String title,
    required String subtitle,
    required T value,
    required T? groupValue,
    required Future<void> Function(T?) onChanged,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
          width: 1.w,
        ),
      ),
      child: RadioListTile<T>(
        title: Text(
          title,
          style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
        ),
        subtitle: Text(
          subtitle,
          style: textTheme.bodySmall?.copyWith(
            fontSize: 12.sp,
            color: colorScheme.tertiaryFixed,
          ),
        ),
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
        activeColor: colorScheme.primary,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      ),
    );
  }
}
