import 'dart:io';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/dashboard/contest/provider/contest_profile_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/service/auth_service.dart';
import '../model/contest_model.dart';
import '../model/contest_profile_model.dart';
import '../model/contest_instance_model.dart';

class ContestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _authService = AuthService();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFunctions _functions =
      FirebaseFunctions.instanceFor(region: 'us-central1');

  // Future<void> saveContestWithAutoId() async {
  //   final contestCollection = _firestore.collection('Contests');
  //   final docRef = contestCollection.doc();
  //   final autoId = docRef.id;
  //   final contest = ContestModel(
  //     docId: autoId,
  //     maxParticipants: 100,
  //     registrationStartDate: Timestamp.fromDate(
  //       Timestamp.now().toDate().add(Duration(days: 1)),
  //     ),
  //     registrationEndDate: Timestamp.fromDate(
  //       Timestamp.now().toDate().add(Duration(days: 28)),
  //     ),
  //     contestId: autoId,
  //     contestName: "Monthly contest",
  //     winningPrize: 1200,
  //     contestType: "monthly",
  //     entryPrice: 100,
  //     totalWinner: 2,
  //     status: "active",
  //     createdAt: Timestamp.now(),
  //     startDate: Timestamp.now(),
  //     endDate: Timestamp.fromDate(
  //       Timestamp.now().toDate().add(Duration(days: 30)),
  //     ),
  //     participants: [
  //       ParticipantModel(
  //         userId: "+923078833709",
  //         joinedAt: Timestamp.now(),
  //         HDID: '1PBFH4SJ',
  //         entries: 2,
  //       ),
  //     ],
  //     winners: [],
  //     prizePool: 2400,
  //     minParticipants: 1,
  //   );

  //   try {
  //     await contestCollection.doc(autoId).set(contest.toJson());
  //     AppLogger.instance.i('Contest saved with auto-generated ID: $autoId');
  //   } catch (e) {
  //     AppLogger.instance.e('Error saving contest', e);
  //     rethrow;
  //   }
  // }

  Stream<List<ContestModel>> streamContestsByType(String contestType) {
    try {
      return _firestore
          .collection('Contests')
          .where('status', isEqualTo: 'active')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return ContestModel.fromJson(data);
        }).where((contest) {
          // Case-insensitive comparison
          return contest.contestType.toLowerCase() == contestType.toLowerCase();
        }).toList();
      });
    } on Exception catch (e) {
      logger.e('Error streaming contests by type', e);
      throw Exception(e);
    }
  }

  /// Stream current active instances by contest type
  /// Only shows instances that are currently active (within their time window)
  /// - Daily: Shows today's instance only
  /// - Weekly: Shows this week's instance only
  /// - Monthly: Shows this month's instance only
  Stream<List<ContestWithInstance>> streamCurrentContestInstances(
      String contestType) {
    try {
      return _firestore
          .collection('Contests')
          .where('status', isEqualTo: 'active')
          .where('contestType', isEqualTo: contestType.toLowerCase())
          .orderBy('createdAt', descending: true)
          .snapshots()
          .asyncMap((snapshot) async {
        final now = DateTime.now();
        final List<ContestWithInstance> currentInstances = [];

        AppLogger.instance.d(
          'Streaming instances',
          {
            'contestType': contestType,
            'parentContestsFound': snapshot.docs.length,
            'currentTime': now.toIso8601String(),
          },
        );

        for (final contestDoc in snapshot.docs) {
          final contestData = contestDoc.data();
          final contest = ContestModel.fromJson(contestData);

          // Fetch instances for this contest
          // Note: Don't filter by status here - we filter by time window instead
          // Instances can be 'pending', 'active', or 'completed'
          final instancesSnapshot = await _firestore
              .collection('Contests')
              .doc(contestDoc.id)
              .collection('instances')
              .orderBy('startDate', descending: false)
              .get();

          AppLogger.instance.d(
            'Fetched instances for contest',
            {
              'contestId': contest.contestId,
              'contestName': contest.contestName,
              'instancesFound': instancesSnapshot.docs.length,
            },
          );

          for (final instanceDoc in instancesSnapshot.docs) {
            final instanceData = instanceDoc.data();
            final instance = ContestInstanceModel.fromJson(instanceData);

            // Skip completed instances
            if (instance.status == 'completed' ||
                instance.status == 'cancelled') {
              AppLogger.instance.d(
                'Skipping completed/cancelled instance',
                {
                  'instanceId': instanceDoc.id,
                  'status': instance.status,
                },
              );
              continue;
            }

            // Check if this instance is currently active (within time window)
            final instanceStart = instance.startDate.toDate();
            final instanceEnd = instance.endDate.toDate();

            AppLogger.instance.d(
              'Checking instance time window',
              {
                'instanceId': instanceDoc.id,
                'instanceNumber': instance.instanceNumber,
                'status': instance.status,
                'startDate': instanceStart.toIso8601String(),
                'endDate': instanceEnd.toIso8601String(),
                'isAfterStart': now.isAfter(instanceStart),
                'isBeforeEnd': now.isBefore(instanceEnd),
                'isInWindow':
                    now.isAfter(instanceStart) && now.isBefore(instanceEnd),
              },
            );

            if (now.isAfter(instanceStart) && now.isBefore(instanceEnd)) {
              // This is the current active instance
              AppLogger.instance.i(
                'Found current active instance',
                {
                  'contestId': contest.contestId,
                  'instanceId': instanceDoc.id,
                  'instanceNumber': instance.instanceNumber,
                },
              );

              currentInstances.add(ContestWithInstance(
                contest: contest,
                instance: instance,
                instanceId: instanceDoc.id,
              ));
              break; // Only one instance per contest should be active at a time
            }
          }
        }

        AppLogger.instance.i(
          'Stream result',
          {
            'contestType': contestType,
            'currentInstancesReturned': currentInstances.length,
          },
        );

        return currentInstances;
      });
    } on Exception catch (e) {
      logger.e('Error streaming current contest instances', e);
      throw Exception(e);
    }
  }

  /// Stream completed instances by contest type (for results)
  Stream<List<ContestWithInstance>> streamCompletedContestInstances(
      String contestType) {
    try {
      return _firestore
          .collection('Contests')
          .where('contestType', isEqualTo: contestType.toLowerCase())
          .orderBy('createdAt', descending: true)
          .snapshots()
          .asyncMap((snapshot) async {
        final List<ContestWithInstance> completedInstances = [];
        final now = DateTime.now();

        logger.i('Fetching completed instances for type: $contestType');
        logger.i('Found ${snapshot.docs.length} contests of type $contestType');

        for (final contestDoc in snapshot.docs) {
          final contestData = contestDoc.data();
          final contest = ContestModel.fromJson(contestData);

          logger.i(
            'Contest: ${contest.contestName} (ID: ${contestDoc.id})',
          );

          // Fetch ALL instances (not just completed) to check which ones have ended
          final allInstancesSnapshot = await _firestore
              .collection('Contests')
              .doc(contestDoc.id)
              .collection('instances')
              .orderBy('endDate', descending: true)
              .get();

          logger.i(
            'Found ${allInstancesSnapshot.docs.length} total instances '
            'for contest ${contest.contestName}',
          );

          for (final instanceDoc in allInstancesSnapshot.docs) {
            final instanceData = instanceDoc.data();
            final instance = ContestInstanceModel.fromJson(instanceData);

            // Include instance if:
            // 1. Status is already "completed", OR
            // 2. The end date has passed (even if status is still pending/active)
            final instanceEndDate = instance.endDate.toDate();
            final isCompleted = instance.status == 'completed';
            final hasEnded = now.isAfter(instanceEndDate);

            logger.i(
              'Instance #${instance.instanceNumber}: Status=${instance.status} '
              'EndDate=$instanceEndDate IsCompleted=$isCompleted '
              'HasEnded=$hasEnded Winners=${instance.winners.length}',
            );

            if (isCompleted || hasEnded) {
              logger.i(
                'Including completed instance #${instance.instanceNumber} '
                'in results',
              );

              completedInstances.add(ContestWithInstance(
                contest: contest,
                instance: instance,
                instanceId: instanceDoc.id,
              ));
            }
          }
        }

        logger.i(
          'Total completed instances fetched: ${completedInstances.length}',
        );

        return completedInstances;
      });
    } on Exception catch (e) {
      logger.e('Error streaming completed contest instances', e);
      throw Exception(e);
    }
  }

  Future<void> saveContestProfile({
    required String name,
    required String address,
    required String email,
    String? filePath,
    required String HDID,
    required String? imageUrl,
    required WidgetRef ref,
    required Function(String msg) onSuccess,
    required Function(String error) onFailed,
  }) async {
    final myId = _authService.getCurrentUser()!.uid;

    String? profilePicUrl;
    try {
      if (filePath != null && filePath.isNotEmpty) {
        final ref = _storage.ref().child('contest_profiles/$myId.jpg');
        final uploadTask = await ref.putFile(File(filePath));
        profilePicUrl = await uploadTask.ref.getDownloadURL();
      }
      // Prepare profile data
      final profileData = {
        'HDID': HDID,
        if (filePath != null && filePath.isNotEmpty)
          'profileImage': profilePicUrl,
        'userId': myId,
        'name': name,
        'address': address,
        'email': email,
        'status': 'pending',
        'updatedAt': Timestamp.now(),
      };
      final callable = _functions.httpsCallable('submitContestProfile');
      await callable.call({
        'name': name,
        'address': address,
        'email': email,
        'HDID': HDID,
        'profileImage': profilePicUrl ?? imageUrl,
      });
      // Analytics: Contest Profile Created
      try {
        await AnalyticsIntegrationHelper.trackContestProfileCreated(
          userId: myId,
          country: null, // Add country if available
        );
      } catch (e) {
        AppLogger.instance.e('Failed to log contest profile analytics', e);
      }
      ref.read(contestProfileProvider.notifier).updateProfileLocally(
          ContestProfileModel(
              HDID: HDID,
              name: name,
              userId: myId,
              address: address,
              status: "pending",
              email: email,
              profileImage: profilePicUrl ?? imageUrl!,
              updatedAt: Timestamp.now()));
      onSuccess(
        "Contest profile saved successfully please wait for approval",
      );
    } catch (e) {
      AppLogger.instance.e('Error saving contest profile', e);
      onFailed("Error saving contest profile");
    }
  }

  Future<String?> getContestProfilerStatus() async {
    final myId = _authService.getCurrentUser()!.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('ContestProfiles')
        .doc(myId)
        .get();

    if (snapshot.exists) {
      return snapshot.data()?['status'] as String?;
    } else {
      return null;
    }
  }

  Future<ContestProfileModel?> getMyContestProfile() async {
    final myId = _authService.getCurrentUser()!.uid;
    final publicRef = _firestore.collection('ContestProfiles').doc(myId);
    final privateRef = _firestore.collection('ContestProfilesPrivate').doc(myId);

    try {
      final results = await Future.wait([publicRef.get(), privateRef.get()]);
      final publicDoc = results[0];
      final privateDoc = results[1];

      if (publicDoc.exists && publicDoc.data() != null) {
        final merged = <String, dynamic>{
          ...publicDoc.data()!,
          ...(privateDoc.exists ? (privateDoc.data() ?? const <String, dynamic>{}) : const <String, dynamic>{}),
        };
        return ContestProfileModel.fromJson(merged);
      } else {
        return null;
      }
    } catch (e) {
      AppLogger.instance.e('Error fetching contest profile', e);
      return null;
    }
  }

  ContestPhase getContestPhase(ContestModel contest) {
    final now = Timestamp.now();

    // if the participants and winners lists is null or empty and the registration has not started yet
    if ((contest.participants == null || contest.participants!.isEmpty) &&
        (contest.winners == null || contest.winners!.isEmpty) &&
        now.compareTo(contest.registrationStartDate) < 0) {
      return ContestPhase.active;
    }
// if the participants and winners lists is null or empty and the registration has  started
    if ((contest.participants == null || contest.participants!.isEmpty) &&
        (contest.winners == null || contest.winners!.isEmpty) &&
        now.compareTo(contest.registrationStartDate) >= 0) {
      return ContestPhase.registering;
    }

    // Check if max participants reached
    final hasMaxParticipants =
        contest.participants!.length >= contest.maxParticipants;

    if (now.compareTo(contest.registrationStartDate) < 0) {
      return ContestPhase.active;
    } else if (now.compareTo(contest.registrationEndDate) < 0 &&
        !hasMaxParticipants) {
      return ContestPhase.registering;
    } else if (now.compareTo(contest.endDate) < 0) {
      return ContestPhase.resultPending;
    } else {
      return ContestPhase.closed;
    }
  }

  Future<void> addParticipantToContest({
    required String docId,
    required String contestId,
    required ParticipantModel participant,
    void Function(String msg)? onSuccess,
    void Function(String error)? onError,
  }) async {
    try {
      final myId = _authService.getCurrentUser()!.uid;
      throw Exception('Contest joins must be performed via Cloud Functions');
      // Analytics: Contest Participation
      try {
        await AnalyticsIntegrationHelper.trackContestParticipation(
          contestId: contestId,
          userId: myId,
          country: participant.country,
          joinedAt: participant.joinedAt,
        );
      } catch (e) {
        AppLogger.instance
            .e('Failed to log contest participation analytics', e);
      }
      onSuccess?.call("Successfully joined contest");
    } catch (e) {
      AppLogger.instance.e("Failed to join contest", e);
      onError?.call(e.toString());
    }
  }

  /// Join a specific contest instance
  /// Users pay entry fee per instance and are added to that instance's participants
  /// participant can have multiple entries
  Future<void> joinContestInstance({
    required String contestId,
    required String instanceId,
    required ParticipantModel participant,
    void Function(String msg)? onSuccess,
    void Function(String error)? onError,
  }) async {
    final myId = _authService.getCurrentUser()!.uid;

    try {
      final callable = _functions.httpsCallable('joinContestInstance');
      await callable.call({
        'contestId': contestId,
        'instanceId': instanceId,
        'participant': participant.toCloudJson(),
      });

      // Analytics: Contest Instance Participation
      try {
        await AnalyticsIntegrationHelper.trackContestParticipation(
          contestId: contestId,
          userId: myId,
          country: null,
          joinedAt: Timestamp.now(),
        );
      } catch (e) {
        AppLogger.instance.e(
          'Failed to log contest instance participation analytics',
          e,
        );
      }

      onSuccess?.call("Successfully joined contest instance!");
    } catch (e) {
      AppLogger.instance.e("Failed to join contest instance", e);
      onError?.call("Failed to join: ${e.toString()}");
    }
  }

  Future<ContestProfileModel?> fetchContestProfileByUserId(
      String userId) async {
    try {
      final querySnapshot =
          await _firestore.collection('ContestProfiles').doc(userId).get();
      if (querySnapshot.exists) {
        return ContestProfileModel.fromJson(querySnapshot.data()!);
      } else {
        AppLogger.instance.w('No contest profile found for userId: $userId');
        return null;
      }
    } catch (e) {
      AppLogger.instance.e('Error fetching contest profile', e);
      return null;
    }
  }

  // Example: Call this where contest gifts are sent
  Future<void> logContestGiftSent({
    required String contestId,
    required String userId,
    required String giftType,
    required int amount,
  }) async {
    try {
      await AnalyticsIntegrationHelper.trackContestGiftSent(
        contestId: contestId,
        userId: userId,
        giftType: giftType,
        amount: amount,
      );
    } catch (e) {
      AppLogger.instance.e('Failed to log contest gift analytics', e);
    }
  }

  // Example: Call this when contest results are finalized
  Future<void> logContestPerformance({
    required String contestId,
    required String userId,
    required int rank,
    required int score,
    required bool isWinner,
  }) async {
    try {
      await AnalyticsIntegrationHelper.trackContestPerformance(
        contestId: contestId,
        userId: userId,
        rank: rank,
        score: score,
        isWinner: isWinner,
      );
    } catch (e) {
      AppLogger.instance.e('Failed to log contest performance analytics', e);
    }
  }

  /// Fetch all instances for a specific contest
  /// Returns a stream of contest instances ordered by instance number
  Stream<List<ContestInstanceModel>> streamContestInstances(String contestId) {
    try {
      return _firestore
          .collection('Contests')
          .doc(contestId)
          .collection('instances')
          .orderBy('instanceNumber', descending: false)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return ContestInstanceModel.fromJson(data);
        }).toList();
      });
    } catch (e) {
      AppLogger.instance.e('Error streaming contest instances', e);
      throw Exception(e);
    }
  }

  /// Fetch a specific contest instance
  Future<ContestInstanceModel?> getContestInstance(
    String contestId,
    String instanceId,
  ) async {
    try {
      final doc = await _firestore
          .collection('Contests')
          .doc(contestId)
          .collection('instances')
          .doc(instanceId)
          .get();

      if (doc.exists && doc.data() != null) {
        return ContestInstanceModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      AppLogger.instance.e('Error fetching contest instance', e);
      return null;
    }
  }

  /// Get the current active instance for a contest
  /// Returns the instance where current time is between startDate and endDate
  Future<ContestInstanceModel?> getCurrentInstance(String contestId) async {
    try {
      final now = Timestamp.now();
      final snapshot = await _firestore
          .collection('Contests')
          .doc(contestId)
          .collection('instances')
          .where('startDate', isLessThanOrEqualTo: now)
          .where('endDate', isGreaterThanOrEqualTo: now)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return ContestInstanceModel.fromJson(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      AppLogger.instance.e('Error fetching current contest instance', e);
      return null;
    }
  }

  /// Get upcoming instances for a contest
  Future<List<ContestInstanceModel>> getUpcomingInstances(
    String contestId,
  ) async {
    try {
      final now = Timestamp.now();
      final snapshot = await _firestore
          .collection('Contests')
          .doc(contestId)
          .collection('instances')
          .where('startDate', isGreaterThan: now)
          .orderBy('startDate', descending: false)
          .limit(10)
          .get();

      return snapshot.docs
          .map((doc) => ContestInstanceModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      AppLogger.instance.e('Error fetching upcoming contest instances', e);
      return [];
    }
  }

  /// Get completed instances for a contest
  Future<List<ContestInstanceModel>> getCompletedInstances(
    String contestId, {
    int limit = 10,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('Contests')
          .doc(contestId)
          .collection('instances')
          .where('status', isEqualTo: 'completed')
          .orderBy('endDate', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ContestInstanceModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      AppLogger.instance.e('Error fetching completed contest instances', e);
      return [];
    }
  }

  /// Check if current user has joined a specific contest instance
  Future<bool> hasJoinedInstance(String contestId, String instanceId) async {
    try {
      final myId = _authService.getCurrentUser()!.uid;
      final instanceDoc = await _firestore
          .collection('Contests')
          .doc(contestId)
          .collection('instances')
          .doc(instanceId)
          .get();

      if (!instanceDoc.exists) return false;

      final participants =
          (instanceDoc.data()?['participants'] as List<dynamic>?)?.map((p) {
                return ParticipantModel.fromJson(p as Map<String, dynamic>);
              }).toList() ??
              [];

      return participants.any((p) => p.userId == myId);
    } catch (e) {
      AppLogger.instance.e('Error checking instance participation', e);
      return false;
    }
  }

  /// Get all instances the current user has joined for a contest
  Future<List<String>> getJoinedInstanceIds(String contestId) async {
    try {
      final myId = _authService.getCurrentUser()!.uid;
      final snapshot = await _firestore
          .collection('Contests')
          .doc(contestId)
          .collection('instances')
          .get();

      final joinedIds = <String>[];
      for (final doc in snapshot.docs) {
        final participants =
            (doc.data()['participants'] as List<dynamic>?)?.map((p) {
                  return ParticipantModel.fromJson(p as Map<String, dynamic>);
                }).toList() ??
                [];

        if (participants.any((p) => p.userId == myId)) {
          joinedIds.add(doc.id);
        }
      }

      return joinedIds;
    } catch (e) {
      AppLogger.instance.e('Error getting joined instances', e);
      return [];
    }
  }

  /// Create a test contest for development/testing purposes
  /// [contestType] can be "daily", "weekly", or "monthly"
  /// [durationDays] specifies how long the contest runs (default varies by type)
  /// [contestFeePercentage] Optional fee percentage for new prize calculation
  /// [entryWinnerCoefficient] Optional coefficient for winner determination
  Future<void> createTestContest({
    required String contestType,
    int? durationDays,
    String? customName,
    int? customEntryPrice,
    int? customWinningPrize,
    int? customMaxParticipants,
    int? customMinParticipants,
    int? customTotalWinner,
    double? contestFeePercentage,
    double? entryWinnerCoefficient,
    void Function(String contestId)? onSuccess,
    void Function(String error)? onError,
  }) async {
    try {
      // Set defaults based on contest type
      int duration;
      String contestName;
      int entryPrice;
      int winningPrize;

      switch (contestType.toLowerCase()) {
        case 'daily':
          duration = durationDays ?? 7; // 7 days = 7 instances
          contestName = customName ?? 'Test Daily Contest (7 Days)';
          entryPrice = customEntryPrice ?? 50;
          winningPrize = customWinningPrize ?? 300;
          break;
        case 'weekly':
          duration = durationDays ?? 21; // 21 days = 3 weeks = 3 instances
          contestName = customName ?? 'Test Weekly Contest (3 Weeks)';
          entryPrice = customEntryPrice ?? 100;
          winningPrize = customWinningPrize ?? 800;
          break;
        case 'monthly':
          duration = durationDays ?? 90; // 90 days = 3 months = 3 instances
          contestName = customName ?? 'Test Monthly Contest (3 Months)';
          entryPrice = customEntryPrice ?? 200;
          winningPrize = customWinningPrize ?? 2000;
          break;
        default:
          onError?.call('Invalid contest type. Use: daily, weekly, or monthly');
          return;
      }

      final now = Timestamp.now();
      final autoId = _firestore.collection('Contests').doc().id;

      // Contest starts now, runs for specified duration
      final startDate = now;
      final endDate = Timestamp.fromDate(
        now.toDate().add(Duration(days: duration)),
      );

      // Registration starts now, ends 1 day before contest ends
      final registrationStartDate = now;
      final registrationEndDate = Timestamp.fromDate(
        now.toDate().add(Duration(days: duration - 1)),
      );

      final contest = ContestModel(
        docId: autoId,
        contestId: autoId,
        contestName: contestName,
        contestType: contestType.toLowerCase(),
        startDate: startDate,
        endDate: endDate,
        registrationStartDate: registrationStartDate,
        registrationEndDate: registrationEndDate,
        entryPrice: entryPrice,
        winningPrize: winningPrize,
        maxParticipants: customMaxParticipants ?? 100,
        minParticipants: customMinParticipants ?? 2,
        totalWinner: customTotalWinner ?? 3,
        status: 'active',
        createdAt: now,
        participants: [], // Parent participants (not used in per-instance model)
        winners: [], // Parent winners (not used in per-instance model)
        prizePool: (customWinningPrize ?? winningPrize) *
            (customTotalWinner ?? 3), // Total prize pool
        contestFeePercentage: contestFeePercentage,
        entryWinnerCoefficient: entryWinnerCoefficient,
      );

      final callable = _functions.httpsCallable('adminCreateContest');
      final res = await callable.call({'contest': contest.toCloudJson()});
      final data = res.data as Map<dynamic, dynamic>;
      final createdId = data['contestId'] as String? ?? autoId;

      AppLogger.instance.i(
        'Test contest created',
        {
          'contestId': createdId,
          'type': contestType,
          'duration': duration,
          'expectedInstances': _calculateExpectedInstances(
            contestType,
            duration,
          ),
        },
      );

      onSuccess?.call(createdId);
    } catch (e) {
      AppLogger.instance.e('Error creating test contest', e);
      onError?.call('Failed to create test contest: ${e.toString()}');
    }
  }

  /// Calculate expected number of instances based on contest type and duration
  /// Debug method to check contest and instance data
  Future<void> debugContestData() async {
    try {
      AppLogger.instance.i('=== DEBUG: Checking Contest Data ===');

      final contestsSnapshot = await _firestore
          .collection('Contests')
          .where('status', isEqualTo: 'active')
          .get();

      AppLogger.instance.i(
        'Total active contests found',
        {'count': contestsSnapshot.docs.length},
      );

      for (final contestDoc in contestsSnapshot.docs) {
        final data = contestDoc.data();
        AppLogger.instance.i(
          'Contest details',
          {
            'id': contestDoc.id,
            'name': data['contestName'],
            'type': data['contestType'],
            'startDate':
                (data['startDate'] as Timestamp).toDate().toIso8601String(),
            'endDate':
                (data['endDate'] as Timestamp).toDate().toIso8601String(),
            'regStartDate': (data['registrationStartDate'] as Timestamp)
                .toDate()
                .toIso8601String(),
            'regEndDate': (data['registrationEndDate'] as Timestamp)
                .toDate()
                .toIso8601String(),
          },
        );

        // Check instances
        final instancesSnapshot = await _firestore
            .collection('Contests')
            .doc(contestDoc.id)
            .collection('instances')
            .get();

        AppLogger.instance.i(
          'Instances for contest',
          {
            'contestId': contestDoc.id,
            'instanceCount': instancesSnapshot.docs.length,
          },
        );

        for (final instanceDoc in instancesSnapshot.docs) {
          final instanceData = instanceDoc.data();
          AppLogger.instance.i(
            'Instance details',
            {
              'instanceId': instanceDoc.id,
              'instanceNumber': instanceData['instanceNumber'],
              'status': instanceData['status'],
              'startDate': (instanceData['startDate'] as Timestamp)
                  .toDate()
                  .toIso8601String(),
              'endDate': (instanceData['endDate'] as Timestamp)
                  .toDate()
                  .toIso8601String(),
              'participantsCount':
                  (instanceData['participants'] as List?)?.length ?? 0,
            },
          );
        }
      }

      AppLogger.instance.i('=== DEBUG: End of Contest Data ===');
    } catch (e, st) {
      AppLogger.instance
          .e('Error in debugContestData', {'error': e, 'stack': st});
    }
  }

  int _calculateExpectedInstances(String contestType, int durationDays) {
    switch (contestType.toLowerCase()) {
      case 'daily':
        return durationDays; // One instance per day
      case 'weekly':
        return (durationDays / 7).ceil(); // One instance per week
      case 'monthly':
        return (durationDays / 30).ceil(); // One instance per month
      default:
        return 0;
    }
  }

  /// Create all three test contests (daily, weekly, monthly) at once
  Future<void> createAllTestContests({
    void Function(Map<String, String> contestIds)? onSuccess,
    void Function(String error)? onError,
  }) async {
    final contestIds = <String, String>{};
    var hasError = false;

    // Create daily contest
    await createTestContest(
      contestType: 'daily',
      durationDays: 7, // 7 daily instances
      onSuccess: (id) {
        contestIds['daily'] = id;
        AppLogger.instance.i('Daily test contest created: $id');
      },
      onError: (error) {
        hasError = true;
        AppLogger.instance.e('Failed to create daily contest', error);
      },
    );

    if (hasError) {
      onError?.call('Failed to create daily contest');
      return;
    }

    // Create weekly contest
    await createTestContest(
      contestType: 'weekly',
      durationDays: 21, // 3 weekly instances
      onSuccess: (id) {
        contestIds['weekly'] = id;
        AppLogger.instance.i('Weekly test contest created: $id');
      },
      onError: (error) {
        hasError = true;
        AppLogger.instance.e('Failed to create weekly contest', error);
      },
    );

    if (hasError) {
      onError?.call('Failed to create weekly contest');
      return;
    }

    // Create monthly contest
    await createTestContest(
      contestType: 'monthly',
      durationDays: 90, // 3 monthly instances
      onSuccess: (id) {
        contestIds['monthly'] = id;
        AppLogger.instance.i('Monthly test contest created: $id');
      },
      onError: (error) {
        hasError = true;
        AppLogger.instance.e('Failed to create monthly contest', error);
      },
    );

    if (hasError) {
      onError?.call('Failed to create monthly contest');
      return;
    }

    // All contests created successfully
    onSuccess?.call(contestIds);
    AppLogger.instance.i(
      'All test contests created successfully',
      contestIds,
    );
  }

  /// Create a quick test contest with minimal parameters for rapid testing
  /// [instanceCount] specifies how many instances you want (overrides duration)
  Future<void> createQuickTestContest({
    required String contestType,
    int instanceCount = 3,
    void Function(String contestId)? onSuccess,
    void Function(String error)? onError,
  }) async {
    int durationDays;

    switch (contestType.toLowerCase()) {
      case 'daily':
        durationDays = instanceCount; // 1 day per instance
        break;
      case 'weekly':
        durationDays = instanceCount * 7; // 7 days per instance
        break;
      case 'monthly':
        durationDays = instanceCount * 30; // 30 days per instance
        break;
      default:
        onError?.call('Invalid contest type. Use: daily, weekly, or monthly');
        return;
    }

    await createTestContest(
      contestType: contestType,
      durationDays: durationDays,
      customName: 'Quick Test - $contestType ($instanceCount instances)',
      customEntryPrice: 10, // Low price for easy testing
      customWinningPrize: 100,
      customMaxParticipants: 50,
      customMinParticipants: 1, // Low minimum for easier testing
      customTotalWinner: 2,
      contestFeePercentage: 10.0, // 10% fee
      entryWinnerCoefficient: 0.015, // 1 winner per ~67 entries
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  /// Create a legacy test contest using old dynamic pricing system
  /// This tests backward compatibility with old contests
  Future<void> createLegacyTestContest({
    required String contestType,
    int instanceCount = 3,
    void Function(String contestId)? onSuccess,
    void Function(String error)? onError,
  }) async {
    int durationDays;

    switch (contestType.toLowerCase()) {
      case 'daily':
        durationDays = instanceCount;
        break;
      case 'weekly':
        durationDays = instanceCount * 7;
        break;
      case 'monthly':
        durationDays = instanceCount * 30;
        break;
      default:
        onError?.call('Invalid contest type. Use: daily, weekly, or monthly');
        return;
    }

    // Legacy contest uses old dynamic pricing fields
    // (entryLimitThreshold, increasePercentage, useDynamicPricing)
    final now = Timestamp.now();
    final contestCollection = _firestore.collection('Contests');
    final docRef = contestCollection.doc();
    final autoId = docRef.id;

    final startDate = now;
    final endDate = Timestamp.fromDate(
      now.toDate().add(Duration(days: durationDays)),
    );
    final registrationStartDate = now;
    final registrationEndDate = Timestamp.fromDate(
      now.toDate().add(Duration(days: durationDays - 1)),
    );

    final contest = ContestModel(
      docId: autoId,
      contestId: autoId,
      contestName: 'Legacy Test - $contestType ($instanceCount instances)',
      contestType: contestType.toLowerCase(),
      startDate: startDate,
      endDate: endDate,
      registrationStartDate: registrationStartDate,
      registrationEndDate: registrationEndDate,
      entryPrice: 10,
      winningPrize: 100,
      maxParticipants: 50,
      minParticipants: 1,
      totalWinner: 2,
      status: 'active',
      createdAt: now,
      participants: [],
      winners: [],
      prizePool: 200,
      // Legacy fields (not used in new system)
      entryLimitThreshold: 50,
      increasePercentage: 10.0,
      useDynamicPricing: true,
    );

    try {
      await docRef.set(contest.toJson());
      AppLogger.instance.i(
        'Legacy test contest created',
        {'contestId': autoId, 'type': contestType},
      );
      onSuccess?.call(autoId);
    } catch (e) {
      AppLogger.instance.e('Error creating legacy test contest', e);
      onError?.call('Failed to create legacy test contest: ${e.toString()}');
    }
  }
}
