import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/model/withdrawal_history_model.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/service/withdrawal_history_export_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents the state of a withdrawal history export operation
class WithdrawalExportState {
  final bool isExporting;
  final String? exportPath;
  final String? error;
  final int? totalItems;

  WithdrawalExportState({
    this.isExporting = false,
    this.exportPath,
    this.error,
    this.totalItems,
  });

  WithdrawalExportState copyWith({
    bool? isExporting,
    String? exportPath,
    String? error,
    int? totalItems,
  }) {
    return WithdrawalExportState(
      isExporting: isExporting ?? this.isExporting,
      exportPath: exportPath ?? this.exportPath,
      error: error ?? this.error,
      totalItems: totalItems ?? this.totalItems,
    );
  }
}

/// Notifier for managing withdrawal history export
class WithdrawalExportNotifier extends StateNotifier<WithdrawalExportState> {
  WithdrawalExportNotifier() : super(WithdrawalExportState());

  /// Export withdrawal history to CSV
  Future<String?> exportWithdrawalHistory({
    required List<WithdrawalHistoryModel> withdrawals,
    required String userId,
    bool includeSummary = true,
    String currencySymbol = '\$',
  }) async {
    try {
      state = state.copyWith(isExporting: true, error: null);

      if (withdrawals.isEmpty) {
        state = state.copyWith(
          isExporting: false,
          error: 'No withdrawals to export',
        );
        return null;
      }

      state = state.copyWith(totalItems: withdrawals.length);

      String? filePath;

      if (includeSummary) {
        filePath = await WithdrawalHistoryExportService.instance
            .exportWithdrawalHistoryWithSummary(
          withdrawals,
          userId: userId,
          currencySymbol: currencySymbol,
        );
      } else {
        filePath = await WithdrawalHistoryExportService.instance
            .exportWithdrawalHistoryToCsv(
          withdrawals,
          userId: userId,
          currencySymbol: currencySymbol,
        );
      }

      state = state.copyWith(
        isExporting: false,
        exportPath: filePath,
      );

      AppLogger.instance.i('Withdrawal history exported to: $filePath');
      return filePath;
    } catch (e) {
      AppLogger.instance.e('Error exporting withdrawal history', e);
      state = state.copyWith(
        isExporting: false,
        error: e.toString(),
      );
      return null;
    }
  }

  /// Export only pending withdrawals
  Future<String?> exportPendingWithdrawals({
    required List<WithdrawalHistoryModel> withdrawals,
    required String userId,
    String currencySymbol = '\$',
  }) async {
    try {
      final pending = WithdrawalHistoryExportService.instance
          .getPendingWithdrawals(withdrawals);

      if (pending.isEmpty) {
        state = state.copyWith(
          error: 'No pending withdrawals to export',
        );
        return null;
      }

      return exportWithdrawalHistory(
        withdrawals: pending,
        userId: userId,
        currencySymbol: currencySymbol,
        includeSummary: true,
      );
    } catch (e) {
      AppLogger.instance.e('Error exporting pending withdrawals', e);
      return null;
    }
  }

  /// Reset export state
  void resetState() {
    state = WithdrawalExportState();
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Riverpod provider for withdrawal history export
final withdrawalExportProvider =
    StateNotifierProvider<WithdrawalExportNotifier, WithdrawalExportState>(
  (ref) {
    return WithdrawalExportNotifier();
  },
);
