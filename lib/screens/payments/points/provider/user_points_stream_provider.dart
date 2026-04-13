import 'package:chattik/screens/payments/points/service/points_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userPointsStreamProvider = StreamProvider.family<int, String>((ref, userId) {
  return PointsService().getUserPointsStream(userId);
});
