import 'package:chattik/core/logging/app_logger.dart';
import 'package:intl/intl.dart';

/// Service to generate CSV formatted data for export
class CsvExportService {
  static final CsvExportService _instance = CsvExportService._();

  CsvExportService._();

  static CsvExportService get instance => _instance;

  /// Escape CSV values (handle commas, quotes, newlines)
  String _escapeCsvValue(dynamic value) {
    if (value == null) return '';

    final stringValue = value.toString();

    // If value contains comma, quote, or newline, wrap in quotes
    if (stringValue.contains(',') ||
        stringValue.contains('"') ||
        stringValue.contains('\n')) {
      // Escape quotes by doubling them
      return '"${stringValue.replaceAll('"', '""')}"';
    }

    return stringValue;
  }

  /// Convert a row (list of values) to CSV format
  String _rowToCsv(List<dynamic> row) {
    return row.map((value) => _escapeCsvValue(value)).join(',');
  }

  /// Generate CSV for reward history
  /// Returns CSV formatted string with headers and data
  String generateRewardHistoryCsv(
    List<Map<String, dynamic>> rewards, {
    required String currencySymbol,
  }) {
    try {
      final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
      final buffer = StringBuffer();

      // CSV Headers
      final headers = [
        'Date',
        'Contest',
        'Instance',
        'Round',
        'Amount ($currencySymbol)',
        'Type',
        'Status',
      ];
      buffer.writeln(_rowToCsv(headers));

      // CSV Rows
      for (final reward in rewards) {
        final date = reward['timestamp'] is DateTime
            ? dateFormat.format(reward['timestamp'] as DateTime)
            : reward['timestamp'] ?? 'N/A';

        final row = [
          date,
          reward['contestName'] ?? reward['contestId'] ?? 'N/A',
          reward['instanceId'] ?? 'N/A',
          reward['instanceNumber'] ?? 'N/A',
          reward['reward'] ?? reward['amount'] ?? 0,
          reward['type'] ?? 'contest_winning',
          reward['status'] ?? 'added',
        ];

        buffer.writeln(_rowToCsv(row));
      }

      AppLogger.instance.i(
        'Generated reward history CSV for ${rewards.length} entries',
      );

      return buffer.toString();
    } catch (e) {
      AppLogger.instance.e('Error generating reward history CSV', e);
      rethrow;
    }
  }

  /// Generate CSV for withdrawal history
  /// Returns CSV formatted string with headers and data
  String generateWithdrawalHistoryCsv(
    List<Map<String, dynamic>> withdrawals, {
    required String currencySymbol,
  }) {
    try {
      final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
      final buffer = StringBuffer();

      // CSV Headers
      final headers = [
        'Date',
        'Amount ($currencySymbol)',
        'Method',
        'Status',
        'Reference',
        'Notes',
      ];
      buffer.writeln(_rowToCsv(headers));

      // CSV Rows
      for (final withdrawal in withdrawals) {
        final date = withdrawal['timestamp'] is DateTime
            ? dateFormat.format(withdrawal['timestamp'] as DateTime)
            : withdrawal['createdAt'] is DateTime
                ? dateFormat.format(withdrawal['createdAt'] as DateTime)
                : withdrawal['date'] ?? 'N/A';

        final row = [
          date,
          withdrawal['amount'] ?? withdrawal['points'] ?? 0,
          withdrawal['method'] ?? withdrawal['paymentMethod'] ?? 'N/A',
          withdrawal['status'] ?? 'pending',
          withdrawal['transactionId'] ?? withdrawal['referenceId'] ?? 'N/A',
          withdrawal['notes'] ?? withdrawal['description'] ?? '',
        ];

        buffer.writeln(_rowToCsv(row));
      }

      AppLogger.instance.i(
        'Generated withdrawal history CSV for ${withdrawals.length} entries',
      );

      return buffer.toString();
    } catch (e) {
      AppLogger.instance.e('Error generating withdrawal history CSV', e);
      rethrow;
    }
  }

  /// Generate CSV for contest history
  /// Returns CSV formatted string with headers and data
  String generateContestHistoryCsv(
    List<Map<String, dynamic>> contests, {
    required String currencySymbol,
  }) {
    try {
      final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
      final buffer = StringBuffer();

      // CSV Headers
      final headers = [
        'Date',
        'Contest',
        'Type',
        'Entry Fee ($currencySymbol)',
        'Amount Won ($currencySymbol)',
        'Did Win',
        'Rank',
      ];
      buffer.writeln(_rowToCsv(headers));

      // CSV Rows
      for (final contest in contests) {
        final date = contest['timestamp'] is DateTime
            ? dateFormat.format(contest['timestamp'] as DateTime)
            : contest['date'] ?? 'N/A';

        final row = [
          date,
          contest['contestName'] ?? contest['contestId'] ?? 'N/A',
          contest['participationType'] ?? contest['type'] ?? 'N/A',
          contest['amountPaid'] ?? contest['entryFee'] ?? 0,
          contest['amountWon'] ?? 0,
          contest['didWin'] == true ? 'Yes' : 'No',
          contest['rank'] ?? 'N/A',
        ];

        buffer.writeln(_rowToCsv(row));
      }

      AppLogger.instance.i(
        'Generated contest history CSV for ${contests.length} entries',
      );

      return buffer.toString();
    } catch (e) {
      AppLogger.instance.e('Error generating contest history CSV', e);
      rethrow;
    }
  }

  /// Generate CSV for transaction summary
  /// Returns CSV formatted string with summary statistics
  String generateTransactionSummaryCsv(
    List<Map<String, dynamic>> transactions, {
    required String currencySymbol,
  }) {
    try {
      final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
      final buffer = StringBuffer();

      // Summary statistics
      num totalIn = 0;
      num totalOut = 0;
      int transactionCount = 0;

      // CSV Headers
      final headers = [
        'Date',
        'Type',
        'Amount ($currencySymbol)',
        'Running Balance ($currencySymbol)',
        'Description',
      ];
      buffer.writeln(_rowToCsv(headers));

      num runningBalance = 0;

      // CSV Rows - sorted by date
      final sorted = List<Map<String, dynamic>>.from(transactions);
      sorted.sort((a, b) {
        final dateA = a['timestamp'] is DateTime
            ? a['timestamp'] as DateTime
            : DateTime.now();
        final dateB = b['timestamp'] is DateTime
            ? b['timestamp'] as DateTime
            : DateTime.now();
        return dateA.compareTo(dateB);
      });

      for (final transaction in sorted) {
        final amount = transaction['amount'] is num
            ? transaction['amount'] as num
            : num.tryParse(transaction['amount'].toString()) ?? 0;

        final type = transaction['type'] ?? 'transfer';
        final isIncoming = transaction['isIncoming'] == true ||
            type.toString().toLowerCase().contains('reward') ||
            type.toString().toLowerCase().contains('earnings');

        if (isIncoming) {
          totalIn += amount;
          runningBalance += amount;
        } else {
          totalOut += amount;
          runningBalance -= amount;
        }

        final date = transaction['timestamp'] is DateTime
            ? dateFormat.format(transaction['timestamp'] as DateTime)
            : 'N/A';

        final row = [
          date,
          type,
          isIncoming ? '+$amount' : '-$amount',
          runningBalance,
          transaction['description'] ?? transaction['notes'] ?? '',
        ];

        buffer.writeln(_rowToCsv(row));
        transactionCount++;
      }

      // Add summary line
      buffer.writeln('');
      buffer.writeln('Summary');
      buffer.writeln('Total Incoming,$currencySymbol$totalIn');
      buffer.writeln('Total Outgoing,$currencySymbol$totalOut');
      buffer.writeln('Net Balance,$currencySymbol${totalIn - totalOut}');
      buffer.writeln('Total Transactions,$transactionCount');

      AppLogger.instance.i(
        'Generated transaction summary CSV for $transactionCount entries',
      );

      return buffer.toString();
    } catch (e) {
      AppLogger.instance.e('Error generating transaction summary CSV', e);
      rethrow;
    }
  }

  /// Generate filename with timestamp for exports
  String generateExportFilename({
    required String type, // 'rewards', 'withdrawals', 'contests', 'summary'
    required DateTime exportDate,
  }) {
    final dateFormat = DateFormat('yyyyMMdd_HHmmss');
    final dateStr = dateFormat.format(exportDate);
    return '${type}_export_$dateStr.csv';
  }
}
