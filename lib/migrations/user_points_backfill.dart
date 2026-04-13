// filepath: /Users/mac/astuteTech/Chattick/lib/migrations/user_points_backfill.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';

class UserPointsBackfill {
  UserPointsBackfill._();
  static final UserPointsBackfill instance = UserPointsBackfill._();

  Future<void> backfillCurrent() async {
    final user = AuthService().getCurrentUser();
    final userId = user?.phoneNumber;
    if (userId == null) return;

    final db = FirebaseFirestore.instance;
    final balanceRef = db
        .collection('Users')
        .doc(userId)
        .collection('user_points')
        .doc('balance');

    // If already exists, nothing to do
    final balSnap = await balanceRef.get();
    if (balSnap.exists) return;

    // Read legacy Users.points to seed earned_points
    final userSnap = await db.collection('Users').doc(userId).get();
    final existingPoints = (userSnap.data()?['points'] as num?)?.toInt() ?? 0;

    await balanceRef.set({
      'user_id': userId,
      'earned_points': existingPoints,
      'purchased_points': 0,
      'updated_at': FieldValue.serverTimestamp(),
      'backfilled_v1': true,
    }, SetOptions(merge: true));
  }
}
