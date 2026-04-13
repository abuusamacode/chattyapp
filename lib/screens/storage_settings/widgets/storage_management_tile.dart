import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../storage_management/storage_management_screen.dart';

/// Settings tile for storage management
class StorageManagementTile extends ConsumerWidget {
  const StorageManagementTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(
        Icons.storage,
        color: colorScheme.primary,
        size: 24.sp,
      ),
      title: Text(
        AppLocalizations.of(context)!.storageManagement,
        style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
      ),
      subtitle: Text(
        AppLocalizations.of(context)!.cleanUpTemporaryFilesAndCache,
        style: textTheme.bodySmall?.copyWith(
          fontSize: 14.sp,
          color: colorScheme.tertiary,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        color: colorScheme.tertiary,
        size: 16.sp,
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const StorageManagementScreen(),
          ),
        );
      },
    );
  }
}
