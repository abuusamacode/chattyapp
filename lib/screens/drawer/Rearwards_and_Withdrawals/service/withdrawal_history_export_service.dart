import 'package:chattik/app_data/service/export/csv_export_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/file_export_service.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/model/withdrawal_history_model.dart';
import 'package:intl/intl.dart';

/// Service to handle withdrawal history export operations
/// Supports CSV export format
class WithdrawalHistoryExportService {
  static final WithdrawalHistoryExportService _instance =
      WithdrawalHistoryExportService._();

  WithdrawalHistoryExportService._();

  static WithdrawalHistoryExportService get instance => _instance;

  /// Export withdrawal history to CSV file
  /// Returns the file path on success
  Future<String?> exportWithdrawalHistoryToCsv(
    List<WithdrawalHistoryModel> withdrawals, {
    required String userId,
    String currencySymbol = '\$',
  }) async {
    try {
      if (withdrawals.isEmpty) {
        AppLogger.instance.w('No withdrawals to export');
        return null;
      }

      // Convert to map format for CSV generation
      final withdrawalsData = withdrawals.map((withdrawal) {
        return {
          'timestamp': withdrawal.createdAt.toDate(),
          'amount': withdrawal.amountUsd,
          'points': withdrawal.points,
          'method': withdrawal.methodType,
          'methodProvider': withdrawal.methodProvider,
          'maskedDisplay': withdrawal.maskedDisplay,
          'status': withdrawal.status,
          'transactionId': withdrawal.requestId,
          'date': withdrawal.createdAt.toDate(),
        };
      }).toList();

      // Generate CSV
      final csvContent = CsvExportService.instance.generateWithdrawalHistoryCsv(
        withdrawalsData,
        currencySymbol: currencySymbol,
      );

      // Export to file
      final filename = CsvExportService.instance.generateExportFilename(
        type: 'withdrawals',
        exportDate: DateTime.now(),
      );

      final filePath = await FileExportService.instance.exportCsvFile(
        filename: filename,
        csvContent: csvContent,
      );

      AppLogger.instance.i(
        'Withdrawal history exported to: $filePath (${withdrawals.length} entries)',
      );

      return filePath;
    } catch (e) {
      AppLogger.instance.e('Error exporting withdrawal history', e);
      rethrow;
    }
  }

  /// Export withdrawal history with additional metadata and summary
  /// Includes summary statistics and status breakdown
  Future<String?> exportWithdrawalHistoryWithSummary(
    List<WithdrawalHistoryModel> withdrawals, {
    required String userId,
    String currencySymbol = '\$',
  }) async {
    try {
      if (withdrawals.isEmpty) {
        AppLogger.instance.w('No withdrawals to export');
        return null;
      }

      // Calculate summary
      final totalRequested = withdrawals.fold<double>(
        0.0,
        (sum, w) => sum + w.amountUsd,
      );
      final totalPoints = withdrawals.fold<int>(0, (sum, w) => sum + w.points);

      final byStatus = <String, int>{};
      final byMethod = <String, int>{};

      for (final withdrawal in withdrawals) {
        byStatus[withdrawal.status] = (byStatus[withdrawal.status] ?? 0) + 1;
        byMethod[withdrawal.methodType] =
            (byMethod[withdrawal.methodType] ?? 0) + 1;
      }

      // Build content
      final buffer = StringBuffer();
      buffer.writeln('=== WITHDRAWAL HISTORY EXPORT ===');
      buffer.writeln('User ID: $userId');
      buffer.writeln(
        'Exported: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}',
      );
      buffer.writeln('');
      buffer.writeln('=== SUMMARY ===');
      buffer.writeln(
        'Total Amount Requested: $currencySymbol${totalRequested.toStringAsFixed(2)}',
      );
      buffer.writeln('Total Points Withdrawn: $totalPoints');
      buffer.writeln('Total Transactions: ${withdrawals.length}');

      // Status breakdown
      buffer.writeln('');
      buffer.writeln('Status Breakdown:');
      byStatus.forEach((status, count) {
        buffer.writeln('  $status: $count');
      });

      // Method breakdown
      buffer.writeln('');
      buffer.writeln('Withdrawal Methods:');
      byMethod.forEach((method, count) {
        buffer.writeln('  $method: $count');
      });

      buffer.writeln('');
      buffer.writeln('=== DETAILED WITHDRAWALS ===');
      buffer.writeln('');

      // Add CSV data
      final csvContent = await _generateWithdrawalHistoryCsvContent(
        withdrawals,
        currencySymbol: currencySymbol,
      );
      buffer.write(csvContent);

      // Export to file
      final filename = CsvExportService.instance.generateExportFilename(
        type: 'withdrawals_summary',
        exportDate: DateTime.now(),
      );

      final filePath = await FileExportService.instance.exportCsvFile(
        filename: filename,
        csvContent: buffer.toString(),
      );

      AppLogger.instance.i(
        'Withdrawal history with summary exported to: $filePath',
      );

      return filePath;
    } catch (e) {
      AppLogger.instance
          .e('Error exporting withdrawal history with summary', e);
      rethrow;
    }
  }

  /// Generate CSV content for withdrawals
  Future<String> _generateWithdrawalHistoryCsvContent(
    List<WithdrawalHistoryModel> withdrawals, {
    required String currencySymbol,
  }) async {
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    final csvService = CsvExportService.instance;

    // CSV Headers
    final headers = [
      'Date',
      'Amount ($currencySymbol)',
      'Points',
      'Method',
      'Status',
      'Reference',
    ];

    // Build CSV
    final buffer = StringBuffer();
    buffer.writeln(csvService._rowToCsvExt(headers));

    // Add rows
    for (final withdrawal in withdrawals) {
      final date = dateFormat.format(withdrawal.createdAt.toDate());
      final row = [
        date,
        withdrawal.amountUsd.toStringAsFixed(2),
        withdrawal.points,
        withdrawal.methodType,
        withdrawal.status,
        withdrawal.requestId,
      ];
      buffer.writeln(csvService._rowToCsvExt(row));
    }

    return buffer.toString();
  }

  /// Get withdrawal statistics for display
  Map<String, dynamic> getWithdrawalStatistics(
    List<WithdrawalHistoryModel> withdrawals,
  ) {
    if (withdrawals.isEmpty) {
      return {
        'totalAmount': 0.0,
        'averageAmount': 0.0,
        'highestAmount': 0.0,
        'lowestAmount': 0.0,
        'totalPoints': 0,
        'byStatus': {},
        'byMethod': {},
      };
    }

    final amounts = withdrawals.map((w) => w.amountUsd).toList();
    final total = amounts.fold<double>(0.0, (sum, a) => sum + a);
    final average = total / withdrawals.length;
    final highest = amounts.reduce((a, b) => a > b ? a : b);
    final lowest = amounts.reduce((a, b) => a < b ? a : b);

    final totalPoints = withdrawals.fold<int>(0, (sum, w) => sum + w.points);

    final byStatus = <String, int>{};
    final byMethod = <String, int>{};

    for (final withdrawal in withdrawals) {
      byStatus[withdrawal.status] = (byStatus[withdrawal.status] ?? 0) + 1;
      byMethod[withdrawal.methodType] =
          (byMethod[withdrawal.methodType] ?? 0) + 1;
    }

    return {
      'totalAmount': total,
      'averageAmount': average,
      'highestAmount': highest,
      'lowestAmount': lowest,
      'totalPoints': totalPoints,
      'entryCount': withdrawals.length,
      'byStatus': byStatus,
      'byMethod': byMethod,
    };
  }

  /// Get pending withdrawals only
  List<WithdrawalHistoryModel> getPendingWithdrawals(
    List<WithdrawalHistoryModel> withdrawals,
  ) {
    return withdrawals
        .where((w) => w.status.toLowerCase() == 'pending')
        .toList();
  }

  /// Get completed withdrawals (approved or successfully paid)
  List<WithdrawalHistoryModel> getCompletedWithdrawals(
    List<WithdrawalHistoryModel> withdrawals,
  ) {
    return withdrawals
        .where((w) =>
            w.status.toLowerCase() == 'approved' ||
            w.status.toLowerCase() == 'completed')
        .toList();
  }

  /// Get failed/rejected withdrawals
  List<WithdrawalHistoryModel> getFailedWithdrawals(
    List<WithdrawalHistoryModel> withdrawals,
  ) {
    return withdrawals
        .where((w) =>
            w.status.toLowerCase() == 'failed' ||
            w.status.toLowerCase() == 'rejected')
        .toList();
  }
}

// Extension methods for CsvExportService
extension CsvExportServiceExtension on CsvExportService {
  String _rowToCsvExt(List<dynamic> row) {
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
