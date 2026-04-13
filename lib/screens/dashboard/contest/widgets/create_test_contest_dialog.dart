import 'package:flutter/material.dart';
import '../service/contest_service.dart';

/// Dialog for creating test contests directly from the app
/// Useful for development and testing
///
/// Features:
/// - Create new contests with new prize calculation system (coefficient-based)
/// - Create legacy contests for backward compatibility testing
/// - Quick test with minimal setup
/// - Full control over all parameters
class CreateTestContestDialog extends StatefulWidget {
  const CreateTestContestDialog({super.key});

  @override
  State<CreateTestContestDialog> createState() =>
      _CreateTestContestDialogState();

  /// Show the dialog
  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const CreateTestContestDialog(),
    );
  }
}

class _CreateTestContestDialogState extends State<CreateTestContestDialog> {
  final _contestService = ContestService();
  String _selectedType = 'daily';
  bool _isCreating = false;
  int _selectedMode = 0; // 0: New System, 1: Legacy System, 2: Quick Test

  final _contestTypes = [
    {'value': 'daily', 'label': 'Daily', 'instances': '7 days = 7 instances'},
    {
      'value': 'weekly',
      'label': 'Weekly',
      'instances': '21 days = 3 instances'
    },
    {
      'value': 'monthly',
      'label': 'Monthly',
      'instances': '90 days = 3 instances'
    },
  ];

  void _createSingleContest() async {
    setState(() => _isCreating = true);

    try {
      if (_selectedMode == 1) {
        // Legacy mode: create with old dynamic pricing
        await _contestService.createLegacyTestContest(
          contestType: _selectedType,
          instanceCount: 7,
          onSuccess: (contestId) {
            if (mounted) {
              Navigator.of(context).pop();
              _showSuccessDialog(
                'Legacy test contest created!',
                'Contest ID: $contestId\n\n'
                    'Uses old dynamic pricing system:\n'
                    '• entryLimitThreshold: 50\n'
                    '• increasePercentage: 10%\n'
                    '• useDynamicPricing: true\n\n'
                    'Instances will be generated automatically.\n'
                    'Check Firestore: Contests/$contestId/instances',
              );
            }
          },
          onError: (error) {
            if (mounted) {
              setState(() => _isCreating = false);
              _showErrorSnackBar(error);
            }
          },
        );
      } else {
        // New system mode (default)
        await _contestService.createTestContest(
          contestType: _selectedType,
          onSuccess: (contestId) {
            if (mounted) {
              Navigator.of(context).pop();
              _showSuccessDialog(
                'Test contest created successfully!',
                'Contest ID: $contestId\n\n'
                    'Uses new prize calculation:\n'
                    '• entryWinnerCoefficient: 0.015 (default)\n'
                    '• contestFeePercentage: not set (optional)\n\n'
                    'Instances will be generated automatically by Cloud Function.\n'
                    'Check Firestore: Contests/$contestId/instances',
              );
            }
          },
          onError: (error) {
            if (mounted) {
              setState(() => _isCreating = false);
              _showErrorSnackBar(error);
            }
          },
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCreating = false);
        _showErrorSnackBar('Error: ${e.toString()}');
      }
    }
  }

  void _createQuickTest() async {
    setState(() => _isCreating = true);

    try {
      await _contestService.createQuickTestContest(
        contestType: _selectedType,
        instanceCount: 3,
        onSuccess: (contestId) {
          if (mounted) {
            Navigator.of(context).pop();
            _showSuccessDialog(
              'Quick test contest created!',
              'Contest ID: $contestId\n'
                  'Type: $_selectedType\n'
                  'Instances: 3\n'
                  'Entry: 10 points (easy testing)\n'
                  'Min participants: 1\n\n'
                  'New system configuration:\n'
                  '• Fee: 10%\n'
                  '• Coefficient: 0.015\n\n'
                  'Check Firestore for instances.',
            );
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() => _isCreating = false);
            _showErrorSnackBar(error);
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isCreating = false);
        _showErrorSnackBar('Error: ${e.toString()}');
      }
    }
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 28),
            const SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: SelectableText(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Test Contest'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select system mode:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  RadioListTile<int>(
                    title: const Text('New System'),
                    subtitle: const Text(
                      'Coefficient-based winners + fee percentage',
                      style: TextStyle(fontSize: 11),
                    ),
                    value: 0,
                    groupValue: _selectedMode,
                    onChanged: _isCreating
                        ? null
                        : (value) {
                            setState(() => _selectedMode = value!);
                          },
                  ),
                  RadioListTile<int>(
                    title: const Text('Legacy System'),
                    subtitle: const Text(
                      'Old dynamic pricing (backward compatibility)',
                      style: TextStyle(fontSize: 11),
                    ),
                    value: 1,
                    groupValue: _selectedMode,
                    onChanged: _isCreating
                        ? null
                        : (value) {
                            setState(() => _selectedMode = value!);
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select contest type:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._contestTypes.map((type) {
              return RadioListTile<String>(
                title: Text(type['label']!),
                subtitle: Text(
                  type['instances']!,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                value: type['value']!,
                groupValue: _selectedType,
                onChanged: _isCreating
                    ? null
                    : (value) {
                        setState(() => _selectedType = value!);
                      },
              );
            }),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline,
                          size: 16, color: Colors.blue[700]),
                      const SizedBox(width: 4),
                      Text(
                        'Note:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '• Instances are auto-generated by Cloud Function\n'
                    '• Each instance starts with empty participants[]\n'
                    '• Users must join each instance separately\n'
                    '• Check Firestore Console to verify',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isCreating ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: _isCreating ? null : _createQuickTest,
          icon: const Icon(Icons.flash_on, size: 18),
          label: const Text('Quick Test'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _isCreating ? null : _createSingleContest,
          child: _isCreating
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create Selected'),
        ),
      ],
    );
  }
}
