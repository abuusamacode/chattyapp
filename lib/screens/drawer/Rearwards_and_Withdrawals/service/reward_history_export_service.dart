import 'package:chattik/app_data/service/export/csv_export_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/file_export_service.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/model/reward_history_model.dart';
import 'package:intl/intl.dart';

/// Service to handle reward history export operations
/// Supports CSV export format
class RewardHistoryExportService {
  static final RewardHistoryExportService _instance =
      RewardHistoryExportService._();

  RewardHistoryExportService._();

  static RewardHistoryExportService get instance => _instance;

  /// Export reward history to CSV file
  /// Returns the file path on success
  Future<String?> exportRewardHistoryToCsv(
    List<RewardHistoryModel> rewards, {
    required String userId,
    String currencySymbol = '\$',
  }) async {
    try {
      if (rewards.isEmpty) {
        AppLogger.instance.w('No rewards to export');
        return null;
      }

      // Convert to map format for CSV generation
      final rewardsData = rewards.map((reward) {
        return {
          'timestamp': reward.addedAt.toDate(),
          'description': reward.description,
          'amount': reward.reward,
          'reward': reward.reward,
          'status': reward.status,
          'docId': reward.docId,
        };
      }).toList();

      // Generate CSV
      final csvContent = CsvExportService.instance.generateRewardHistoryCsv(
        rewardsData,
        currencySymbol: currencySymbol,
      );

      // Export to file
      final filename = CsvExportService.instance.generateExportFilename(
        type: 'rewards',
        exportDate: DateTime.now(),
      );

      final filePath = await FileExportService.instance.exportCsvFile(
        filename: filename,
        csvContent: csvContent,
      );

      AppLogger.instance.i(
        'Reward history exported to: $filePath (${rewards.length} entries)',
      );

      return filePath;
    } catch (e) {
      AppLogger.instance.e('Error exporting reward history', e);
      rethrow;
    }
  }

  /// Export reward history with additional metadata
  /// Includes summary statistics
  Future<String?> exportRewardHistoryWithSummary(
    List<RewardHistoryModel> rewards, {
    required String userId,
    String currencySymbol = '\$',
  }) async {
    try {
      if (rewards.isEmpty) {
        AppLogger.instance.w('No rewards to export');
        return null;
      }

      // Calculate summary
      final totalRewards = rewards.fold<int>(0, (sum, r) => sum + r.reward);
      final byStatus = <String, int>{};
      for (final reward in rewards) {
        byStatus[reward.status] = (byStatus[reward.status] ?? 0) + 1;
      }

      // Build content
      final buffer = StringBuffer();
      buffer.writeln('=== REWARD HISTORY EXPORT ===');
      buffer.writeln('User ID: $userId');
      buffer.writeln(
          'Exported: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}');
      buffer.writeln('');
      buffer.writeln('=== SUMMARY ===');
      buffer.writeln('Total Rewards: $currencySymbol$totalRewards');
      buffer.writeln('Total Entries: ${rewards.length}');

      // Status breakdown
      buffer.writeln('');
      buffer.writeln('Status Breakdown:');
      byStatus.forEach((status, count) {
        buffer.writeln('  $status: $count');
      });

      buffer.writeln('');
      buffer.writeln('=== DETAILED REWARDS ===');
      buffer.writeln('');

      // Add CSV data
      final csvContent = await _generateRewardHistoryCsvContent(
        rewards,
        currencySymbol: currencySymbol,
      );
      buffer.write(csvContent);

      // Export to file
      final filename = CsvExportService.instance.generateExportFilename(
        type: 'rewards_summary',
        exportDate: DateTime.now(),
      );

      final filePath = await FileExportService.instance.exportCsvFile(
        filename: filename,
        csvContent: buffer.toString(),
      );

      AppLogger.instance.i(
        'Reward history with summary exported to: $filePath',
      );

      return filePath;
    } catch (e) {
      AppLogger.instance.e('Error exporting reward history with summary', e);
      rethrow;
    }
  }

  /// Generate CSV content for rewards
  Future<String> _generateRewardHistoryCsvContent(
    List<RewardHistoryModel> rewards, {
    required String currencySymbol,
  }) async {
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    final csvService = CsvExportService.instance;

    // CSV Headers
    final headers = [
      'Date',
      'Description',
      'Amount ($currencySymbol)',
      'Status'
    ];

    // Build CSV
    final buffer = StringBuffer();
    buffer.writeln(csvService._rowToCsv(headers));

    // Add rows
    for (final reward in rewards) {
      final date = dateFormat.format(reward.addedAt.toDate());
      final row = [
        date,
        reward.description,
        reward.reward,
        reward.status,
      ];
      buffer.writeln(csvService._rowToCsv(row));
    }

    return buffer.toString();
  }

  /// Get reward statistics for display
  Map<String, dynamic> getRewardStatistics(
    List<RewardHistoryModel> rewards,
  ) {
    if (rewards.isEmpty) {
      return {
        'totalRewards': 0,
        'averageReward': 0,
        'highestReward': 0,
        'lowestReward': 0,
        'byStatus': {},
      };
    }

    final total = rewards.fold<int>(0, (sum, r) => sum + r.reward);
    final average = total ~/ rewards.length;
    final highest =
        rewards.map((r) => r.reward).reduce((a, b) => a > b ? a : b);
    final lowest = rewards.map((r) => r.reward).reduce((a, b) => a < b ? a : b);

    final byStatus = <String, int>{};
    for (final reward in rewards) {
      byStatus[reward.status] = (byStatus[reward.status] ?? 0) + 1;
    }

    return {
      'totalRewards': total,
      'averageReward': average,
      'highestReward': highest,
      'lowestReward': lowest,
      'entryCount': rewards.length,
      'byStatus': byStatus,
    };
  }
}

// Extension method for CsvExportService to expose _rowToCsv
extension CsvExportServiceExt on CsvExportService {
  String _rowToCsv(List<dynamic> row) {
    return row.map((value) => _escapeCsvValueExt(value)).join(',');
  }

  String _escapeCsvValueExt(dynamic value) {
    if (value == null) return '';

    final stringValue = value.toString();

    if (stringValue.contains(',') ||
        stringValue.contains('"') ||
        stringValue.contains('\n')) {
      return '"${stringValue.replaceAll('"', '""')}"';
    }

    return stringValue;
  }
}
