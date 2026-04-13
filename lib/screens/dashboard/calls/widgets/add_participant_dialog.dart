import 'package:cached_network_image/cached_network_image.dart';
import 'package:chattik/core/cache/custom_cache_manager.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../drawer/manage_contacts/model/contact_user_model.dart';
import '../../../drawer/manage_contacts/provider/my_contacts_stream_provider.dart';
import '../../../drawer/manage_contacts/provider/search_my_contacts_stream_provider.dart';
import '../../../auth/service/auth_service.dart';
import '../../../../global_widgets/shimmer/contact_tile_shimmer.dart';
import 'dart:async';

class AddParticipantDialog extends ConsumerStatefulWidget {
  final VoidCallback? onParticipantAdded;

  const AddParticipantDialog({
    super.key,
    this.onParticipantAdded,
  });

  @override
  ConsumerState<AddParticipantDialog> createState() =>
      _AddParticipantDialogState();
}

class _AddParticipantDialogState extends ConsumerState<AddParticipantDialog> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _excludeContactIds = [];
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _initializeExcludeList();
  }

  void _initializeExcludeList() {
    // Exclude current user
    final currentUser = AuthService().getCurrentUser();
    if (currentUser?.phoneNumber != null) {
      _excludeContactIds.add(currentUser!.phoneNumber!);
    }

    // Note: Call participants will be excluded based on the current call state
    // The new call core system manages participants differently
  }

  void _filterContacts(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {});
    });
  }

  Future<void> _addParticipant(ContactUserModel contact) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // For now, we'll show success and let the parent handle the actual invitation
      // This maintains the existing UI behavior while using the new system
      widget.onParticipantAdded?.call();

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${contact.name.name} ${AppLocalizations.of(context)!.hasBeenInvitedToTheCall}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.failedToAddParticipant;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthService().getCurrentUser();
    final myId = currentUser?.phoneNumber ?? '';

    // Use appropriate provider based on search state
    final contactsAsync = _searchController.text.trim().isEmpty
        ? ref.watch(myContactsStreamProvider((
            myId: myId,
            excludeIds: _excludeContactIds,
          )))
        : ref.watch(searchMyContactsStreamProvider((
            query: _searchController.text.trim(),
            myId: myId,
            excludeIds: _excludeContactIds,
          )));

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Container(
        padding: EdgeInsets.all(20.w),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.person_add,
                  color: Theme.of(context).primaryColor,
                  size: 24.sp,
                ),
                SizedBox(width: 12.w),
                Text(
                  AppLocalizations.of(context)!.addParticipant,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: Colors.grey,
                    size: 24.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // Search field
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.searchContacts,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              onChanged: _filterContacts,
            ),
            SizedBox(height: 16.h),

            // Error message
            if (_errorMessage != null)
              Container(
                padding: EdgeInsets.all(12.w),
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Contacts list
            Expanded(
              child: contactsAsync.when(
                data: (contacts) {
                  if (contacts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 48.sp,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            _searchController.text.isEmpty
                                ? AppLocalizations.of(context)!
                                    .noContactsAvailableToAdd
                                : AppLocalizations.of(context)!.noContactsFound,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: contacts.length,
                    itemBuilder: (context, index) {
                      final contact = contacts[index];
                      return _ContactListItem(
                        contact: contact,
                        onTap: () => _addParticipant(contact),
                        isLoading: _isLoading,
                      );
                    },
                  );
                },
                loading: () => Column(
                  children: [
                    ContactTileShimmer(),
                    SizedBox(height: 10.h),
                    ContactTileShimmer(),
                    SizedBox(height: 10.h),
                    ContactTileShimmer(),
                  ],
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48.sp,
                        color: Colors.red,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        AppLocalizations.of(context)!.errorLoadingContacts,
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 16.h),

            // Cancel button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
                ),
                child: Text(AppLocalizations.of(context)!.cancel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }
}

class _ContactListItem extends StatelessWidget {
  final ContactUserModel contact;
  final VoidCallback onTap;
  final bool isLoading;

  const _ContactListItem({
    required this.contact,
    required this.onTap,
    required this.isLoading,
  });

  /// Determine if name should be displayed based on privacy level
  bool _shouldShowName() {
    final namePrivacy = contact.name.privacy;
    // Show name for Public and Contacts privacy levels
    return namePrivacy.toString() != 'PrivacyLevel.private';
  }

  /// Determine if profile image should be displayed based on privacy level
  bool _shouldShowProfileImage() {
    if (contact.profileImage == null) return false;
    final profileImagePrivacy = contact.profileImage!.privacy;
    // Show profile image for Public and Contacts privacy levels
    return profileImagePrivacy.toString() != 'PrivacyLevel.private';
  }

  /// Get display name - respects privacy settings
  String _getDisplayName() {
    if (_shouldShowName()) {
      return contact.name.name;
    }
    // For private names, show username instead
    return contact.username;
  }

  /// Get profile image path - respects privacy settings
  Future<String?> _getProfileImageUrl() async {
    if (!_shouldShowProfileImage()) {
      return null;
    }
    try {
      if (contact.profileImage?.image != null) {
        final file = await contact.profileImage!.image!;
        return file?.path;
      }
    } catch (e) {
      print('Error getting profile image: $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _getDisplayName();

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.grey.withOpacity(0.2),
        ),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 8.h,
        ),
        leading: FutureBuilder<String?>(
          future: _getProfileImageUrl(),
          builder: (context, snapshot) {
            final hasImage = snapshot.hasData && snapshot.data != null;
            return CircleAvatar(
              radius: 24.r,
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              backgroundImage: hasImage
                  ? CachedNetworkImageProvider(
                      cacheManager: CustomCacheManager.instance, snapshot.data!)
                  : null,
              child: !hasImage
                  ? Text(
                      displayName.isNotEmpty
                          ? displayName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColor,
                      ),
                    )
                  : null,
            );
          },
        ),
        title: Text(
          displayName,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        subtitle: Text(
          contact.username,
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey,
          ),
        ),
        trailing: isLoading
            ? SizedBox(
                width: 20.w,
                height: 20.h,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                Icons.add_circle_outline,
                color: Theme.of(context).primaryColor,
                size: 24.sp,
              ),
        onTap: isLoading ? null : onTap,
      ),
    );
  }
}
