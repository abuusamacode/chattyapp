// filepath: /Users/mac/astuteTech/Chattick/lib/app_data/service/points/admin_config_service.dart
import 'package:chattik/core/logging/app_logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminConfig {
  final int minWithdrawThreshold; // points
  final double pointToMoneyRate; // currency per point
  final double giftConversionRate; // 0.0 - 1.0
  final DateTime? lastUpdated;

  const AdminConfig({
    required this.minWithdrawThreshold,
    required this.pointToMoneyRate,
    required this.giftConversionRate,
    this.lastUpdated,
  });

  factory AdminConfig.fromMap(Map<String, dynamic> map) {
    return AdminConfig(
      minWithdrawThreshold:
          (map['min_withdraw_threshold'] as num?)?.toInt() ?? 0,
      pointToMoneyRate: (map['point_to_money_rate'] as num?)?.toDouble() ??
          0.001, // default 1000 pts = $1
      giftConversionRate:
          (map['gift_conversion_rate'] as num?)?.toDouble() ?? 0.1,
      lastUpdated: (map['last_updated'] is Timestamp)
          ? (map['last_updated'] as Timestamp).toDate()
          : null,
    );
  }
}

class AdminConfigService {
  AdminConfigService._();
  static final AdminConfigService instance = AdminConfigService._();

  final _firestore = FirebaseFirestore.instance;
  final _docPath = 'AppData/withdraw_config';

  Stream<AdminConfig> watch() {
    return _firestore.doc(_docPath).snapshots().map((s) {
      final data = s.data();
      if (data == null) {
        return const AdminConfig(
          minWithdrawThreshold: 0,
          pointToMoneyRate: 0.001,
          giftConversionRate: 0.1,
        );
      }
      AppLogger.instance.d("Fetched admin config", data);
      return AdminConfig.fromMap(data);
    });
  }

  Future<AdminConfig> getOnce() async {
    final s = await _firestore.doc(_docPath).get();
    final data = s.data();
    if (data == null) {
      return const AdminConfig(
        minWithdrawThreshold: 0,
        pointToMoneyRate: 0.001,
        giftConversionRate: 0.1,
      );
    }
    AppLogger.instance.d("Fetched admin config", data);
    return AdminConfig.fromMap(data);
  }
}
