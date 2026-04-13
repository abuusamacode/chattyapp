import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/app_data/service/multi_select/multi_select_controller_v2.dart';

/// A toolbar widget that displays multi-selection information and action buttons
class SelectionToolbar extends StatelessWidget {
  final MultiSelectState state;
  final VoidCallback onCopy;
  final VoidCallback onForward;
  final VoidCallback onDelete;
  final VoidCallback onSaveAttachments;
  final VoidCallback onCancel;
  final VoidCallback? onPin;
  final VoidCallback? onStar;
  final VoidCallback? onReply;
  final VoidCallback? onExport;
  final bool isSingleSelection;

  const SelectionToolbar({
    super.key,
    required this.state,
    required this.onCopy,
    required this.onForward,
    required this.onDelete,
    required this.onSaveAttachments,
    required this.onCancel,
    this.onPin,
    this.onStar,
    this.onReply,
    this.onExport,
    this.isSingleSelection = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isSingleMsg = state.selectedMessageIds.length == 1;

    return Container(
      color: colorScheme.surface,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main toolbar row
          Row(
            children: [
              // Selection count
              Expanded(
                child: Text(
                  '${state.selectedMessageIds.length} selected',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Copy button
              _ToolbarButton(
                icon: Icons.copy,
                tooltip: 'Copy (${state.capabilities.totalCopyable})',
                enabled: state.capabilities.canCopy,
                onPressed: state.capabilities.canCopy ? onCopy : null,
              ),

              // Forward button
              _ToolbarButton(
                icon: Icons.forward,
                tooltip: 'Forward (${state.capabilities.totalForwardable})',
                enabled: state.capabilities.canForward,
                onPressed: state.capabilities.canForward ? onForward : null,
              ),

              // Delete button
              _ToolbarButton(
                icon: Icons.delete,
                tooltip: 'Delete (${state.capabilities.totalDeletable})',
                enabled: state.capabilities.canDelete,
                onPressed: state.capabilities.canDelete ? onDelete : null,
                isDestructive: true,
              ),

              // Save attachments button
              // _ToolbarButton(
              //   icon: Icons.save_alt,
              //   tooltip: 'Save (${state.capabilities.totalWithAttachments})',
              //   enabled: state.capabilities.canSaveAttachments,
              //   onPressed: state.capabilities.canSaveAttachments
              //       ? onSaveAttachments
              //       : null,
              // ),

              // Export button
              if (onExport != null)
                _ToolbarButton(
                  icon: Icons.download_outlined,
                  tooltip: 'Export',
                  enabled: true,
                  onPressed: onExport,
                ),

              // Cancel button
              IconButton(
                icon: Icon(Icons.close),
                onPressed: onCancel,
                tooltip: 'Cancel',
              ),
            ],
          ),

          // Single message options (only show when exactly one message is selected)
          if (isSingleMsg)
            Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  if (onPin != null)
                    _ToolbarButton(
                      icon: Icons.push_pin_outlined,
                      tooltip: 'Pin',
                      enabled: true,
                      onPressed: onPin,
                    ),
                  if (onStar != null)
                    _ToolbarButton(
                      icon: Icons.star_outline,
                      tooltip: 'Star',
                      enabled: true,
                      onPressed: onStar,
                    ),
                  if (onReply != null)
                    _ToolbarButton(
                      icon: Icons.reply,
                      tooltip: 'Reply',
                      enabled: true,
                      onPressed: onReply,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Individual toolbar button with enabled/disabled state
class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback? onPressed;
  final bool isDestructive;

  const _ToolbarButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    this.onPressed,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icon),
        onPressed: enabled ? onPressed : null,
        color: isDestructive
            ? (enabled ? Colors.red : Colors.grey.shade400)
            : (enabled ? colorScheme.primary : Colors.grey.shade400),
        tooltip: tooltip,
      ),
    );
  }
}
