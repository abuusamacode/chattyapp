import 'package:flutter/material.dart';

/// A reusable export button widget
/// Shows loading state during export and supports custom callbacks
class ExportButton extends StatefulWidget {
  final bool isLoading;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? width;
  final double? height;
  final EdgeInsets? padding;

  const ExportButton({
    super.key,
    required this.isLoading,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.width,
    this.height,
    this.padding,
  });

  @override
  State<ExportButton> createState() => _ExportButtonState();
}

class _ExportButtonState extends State<ExportButton> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: widget.padding ?? EdgeInsets.zero,
      child: ElevatedButton.icon(
        onPressed: widget.isLoading ? null : widget.onPressed,
        icon: widget.isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    widget.foregroundColor ?? colorScheme.onPrimary,
                  ),
                ),
              )
            : Icon(widget.icon),
        label: Text(
          widget.isLoading ? '${widget.label}...' : widget.label,
          style: textTheme.labelLarge,
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.backgroundColor ?? colorScheme.primary,
          foregroundColor: widget.foregroundColor ?? colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.surfaceContainerHighest,
          minimumSize: widget.width != null || widget.height != null
              ? Size(
                  widget.width ?? 0,
                  widget.height ?? 0,
                )
              : null,
        ),
      ),
    );
  }
}

/// A dialog to show export options and progress
class ExportProgressDialog extends StatelessWidget {
  final String title;
  final String message;
  final bool isExporting;
  final int? processedCount;
  final int? totalCount;
  final VoidCallback? onCancel;
  final String? exportPath;

  const ExportProgressDialog({
    super.key,
    required this.title,
    required this.message,
    required this.isExporting,
    this.processedCount,
    this.totalCount,
    this.onCancel,
    this.exportPath,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: textTheme.bodyMedium,
          ),
          if (isExporting && processedCount != null && totalCount != null) ...[
            SizedBox(height: 16),
            LinearProgressIndicator(
              value: processedCount! / totalCount!,
              backgroundColor: colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
            ),
            SizedBox(height: 12),
            Text(
              '$processedCount/$totalCount',
              style: textTheme.labelSmall,
            ),
          ],
          if (!isExporting && exportPath != null) ...[
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'File saved: ${exportPath!.split('/').last}',
                style: textTheme.labelSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
      actions: [
        if (isExporting && onCancel != null)
          TextButton(
            onPressed: onCancel,
            child: Text('Cancel'),
          ),
        if (!isExporting)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
      ],
    );
  }
}

/// A snackbar for export success/error messages
void showExportSnackbar(
  BuildContext context, {
  required String message,
  required bool isSuccess,
  VoidCallback? onShareTap,
  VoidCallback? onDismiss,
}) {
  final snackBar = SnackBar(
    content: Row(
      children: [
        Icon(
          isSuccess ? Icons.check_circle : Icons.error,
          color: isSuccess
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.error,
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(message),
        ),
        if (isSuccess && onShareTap != null)
          TextButton(
            onPressed: onShareTap,
            child: Text(
              'Share',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
      ],
    ),
    duration: Duration(seconds: isSuccess ? 5 : 3),
    onVisible: () {},
  );

  ScaffoldMessenger.of(context).showSnackBar(snackBar);
  onDismiss?.call();
}

/// Dialog showing privacy policy for message export
/// Explains the three-check validation criteria
void showExportPrivacyDialog(
  BuildContext context, {
  required VoidCallback onConfirm,
  VoidCallback? onCancel,
}) {
  final textTheme = Theme.of(context).textTheme;
  final colorScheme = Theme.of(context).colorScheme;

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.privacy_tip_outlined,
            color: colorScheme.tertiary,
          ),
          const SizedBox(width: 12),
          Text(
            'Privacy Policy Notice',
            style: textTheme.bodyLarge,
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Due to strict app privacy policy, only messages with ALL three of the following settings enabled will be exported:',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            _PrivacyCheckItem(
              icon: Icons.check_circle_outline,
              title: 'Message Export',
              description: 'Message export setting is enabled',
              color: colorScheme.primary,
            ),
            const SizedBox(height: 12),
            _PrivacyCheckItem(
              icon: Icons.check_circle_outline,
              title: 'Copy/Share/Forward',
              description: 'Copy, share, or forward is enabled',
              color: colorScheme.primary,
            ),
            const SizedBox(height: 12),
            _PrivacyCheckItem(
              icon: Icons.check_circle_outline,
              title: 'Screenshots',
              description: 'Screenshots setting is enabled',
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outlined,
                    color: colorScheme.tertiary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Messages not meeting these criteria will be automatically skipped.',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(ctx);
            onCancel?.call();
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(ctx);
            onConfirm();
          },
          child: const Text('Proceed with Export'),
        ),
      ],
    ),
  );
}

/// Helper widget for privacy check items
class _PrivacyCheckItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _PrivacyCheckItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: color,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: textTheme.bodySmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withAlpha(180),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
