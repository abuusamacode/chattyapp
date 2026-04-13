import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/model/reward_history_model.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/service/reward_history_export_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents the state of a reward history export operation
class RewardExportState {
  final bool isExporting;
  final String? exportPath;
  final String? error;
  final int? totalItems;

  RewardExportState({
    this.isExporting = false,
    this.exportPath,
    this.error,
    this.totalItems,
  });

  RewardExportState copyWith({
    bool? isExporting,
    String? exportPath,
    String? error,
    int? totalItems,
  }) {
    return RewardExportState(
      isExporting: isExporting ?? this.isExporting,
      exportPath: exportPath ?? this.exportPath,
      error: error ?? this.error,
      totalItems: totalItems ?? this.totalItems,
    );
  }
}

/// Notifier for managing reward history export
class RewardExportNotifier extends StateNotifier<RewardExportState> {
  RewardExportNotifier() : super(RewardExportState());

  /// Export reward history to CSV
  Future<String?> exportRewardHistory({
    required List<RewardHistoryModel> rewards,
    required String userId,
    bool includeSummary = true,
    String currencySymbol = '\$',
  }) async {
    try {
      state = state.copyWith(isExporting: true, error: null);

      if (rewards.isEmpty) {
        state = state.copyWith(
          isExporting: false,
          error: 'No rewards to export',
        );
        return null;
      }

      state = state.copyWith(totalItems: rewards.length);

      String? filePath;

      if (includeSummary) {
        filePath = await RewardHistoryExportService.instance
            .exportRewardHistoryWithSummary(
          rewards,
          userId: userId,
          currencySymbol: currencySymbol,
        );
      } else {
        filePath =
            await RewardHistoryExportService.instance.exportRewardHistoryToCsv(
          rewards,
          userId: userId,
          currencySymbol: currencySymbol,
        );
      }

      state = state.copyWith(
        isExporting: false,
        exportPath: filePath,
      );

      AppLogger.instance.i('Reward history exported to: $filePath');
      return filePath;
    } catch (e) {
      AppLogger.instance.e('Error exporting reward history', e);
      state = state.copyWith(
        isExporting: false,
        error: e.toString(),
      );
      return null;
    }
  }

  /// Reset export state
  void resetState() {
    state = RewardExportState();
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Riverpod provider for reward history export
final rewardExportProvider =
    StateNotifierProvider<RewardExportNotifier, RewardExportState>((ref) {
  return RewardExportNotifier();
});
