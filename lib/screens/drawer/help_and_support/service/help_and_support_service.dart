import 'package:chattik/screens/drawer/help_and_support/model/faq_model.dart';
import 'package:chattik/screens/drawer/help_and_support/model/tutorial_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chattik/app_data/service/analytics/instrumenters/faq_analytics.dart';
import 'package:chattik/app_data/service/analytics/instrumenters/tutorial_analytics.dart';

class HelpAndSupportService {
  final FirebaseFirestore _database = FirebaseFirestore.instance;

  // fetch faqs from firebase
  Future<List<FaqModel>> fetchFaqs() async {
    try {
      final snapshot = await _database.collection('faqs').get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => FaqModel.fromJson({...doc.data(), 'id': doc.id}))
            .toList();
      } else {
        throw Exception('No FAQs found');
      }
    } catch (e) {
      throw Exception('Failed to fetch FAQs: $e');
    }
  }

  // fetch tutorials from firebase
  Future<List<TutorialModel>> fetchTutorials() async {
    try {
      final snapshot = await _database.collection('tutorials').get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => TutorialModel.fromJson({...doc.data(), 'id': doc.id}))
            .toList();
      } else {
        throw Exception('No tutorials found');
      }
    } catch (e) {
      throw Exception('Failed to fetch tutorials: $e');
    }
  }

  // React to a FAQ (like/dislike). Requires a signed-in user to avoid duplicate votes.
  Future<void> reactToFaq(String faqId, String reaction) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final docRef = _database.collection('faqs').doc(faqId);
    final reactionRef = docRef.collection('reactions').doc(uid ?? '');

    if (uid == null) {
      throw Exception('User not signed in');
    }

    await _database.runTransaction((tx) async {
      final docSnap = await tx.get(docRef);
      final reactionSnap = await tx.get(reactionRef);

      int likes = (docSnap.data()?['likes'] ?? 0) as int;
      int dislikes = (docSnap.data()?['dislikes'] ?? 0) as int;
      final prev = reactionSnap.exists
          ? (reactionSnap.data()?['reaction'] as String?)
          : null;

      if (prev == reaction) {
        // toggle off
        if (reaction == 'like') likes = (likes - 1).clamp(0, likes);
        if (reaction == 'dislike') dislikes = (dislikes - 1).clamp(0, dislikes);
        tx.update(docRef, {'likes': likes, 'dislikes': dislikes});
        tx.delete(reactionRef);
      } else {
        if (prev == 'like') likes = (likes - 1).clamp(0, likes);
        if (prev == 'dislike') dislikes = (dislikes - 1).clamp(0, dislikes);
        if (reaction == 'like') likes++;
        if (reaction == 'dislike') dislikes++;
        tx.update(docRef, {'likes': likes, 'dislikes': dislikes});
        tx.set(reactionRef, {'reaction': reaction});
      }
    });

    // Analytics (domain instrumenter)
    try {
      await FaqAnalytics().logFaqReaction(
        faqId: faqId,
        reaction: reaction,
        userId: FirebaseAuth.instance.currentUser?.uid,
      );
    } catch (_) {}
    return;
  }

  // React to a Tutorial (like/dislike). Same behavior as reactToFaq.
  Future<void> reactToTutorial(String tutorialId, String reaction) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final docRef = _database.collection('tutorials').doc(tutorialId);
    final reactionRef = docRef.collection('reactions').doc(uid ?? '');

    if (uid == null) {
      throw Exception('User not signed in');
    }

    await _database.runTransaction((tx) async {
      final docSnap = await tx.get(docRef);
      final reactionSnap = await tx.get(reactionRef);

      int likes = (docSnap.data()?['likes'] ?? 0) as int;
      int dislikes = (docSnap.data()?['dislikes'] ?? 0) as int;
      final prev = reactionSnap.exists
          ? (reactionSnap.data()?['reaction'] as String?)
          : null;

      if (prev == reaction) {
        if (reaction == 'like') likes = (likes - 1).clamp(0, likes);
        if (reaction == 'dislike') dislikes = (dislikes - 1).clamp(0, dislikes);
        tx.update(docRef, {'likes': likes, 'dislikes': dislikes});
        tx.delete(reactionRef);
      } else {
        if (prev == 'like') likes = (likes - 1).clamp(0, likes);
        if (prev == 'dislike') dislikes = (dislikes - 1).clamp(0, dislikes);
        if (reaction == 'like') likes++;
        if (reaction == 'dislike') dislikes++;
        tx.update(docRef, {'likes': likes, 'dislikes': dislikes});
        tx.set(reactionRef, {'reaction': reaction});
      }
    });

    // Analytics (domain instrumenter)
    try {
      await TutorialAnalytics().logEvent('tutorial_reaction', parameters: {
        'tutorial_id': tutorialId,
        'reaction': reaction,
        'user_id': FirebaseAuth.instance.currentUser?.uid,
      });
    } catch (_) {}
    return;
  }

  /// Fetch current user's reactions for given FAQ ids. Returns map of faqId->reaction
  Future<Map<String, String>> fetchUserReactionsForFaqs(
      List<String> faqIds) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return {};

    final Map<String, String> result = {};
    for (final id in faqIds) {
      try {
        final doc = await _database
            .collection('faqs')
            .doc(id)
            .collection('reactions')
            .doc(uid)
            .get();
        if (doc.exists) {
          final reaction = (doc.data()?['reaction'] as String?) ?? '';
          if (reaction.isNotEmpty) result[id] = reaction;
        }
      } catch (_) {}
    }
    return result;
  }

  /// Fetch current user's reactions for given Tutorial ids. Returns map of tutorialId->reaction
  Future<Map<String, String>> fetchUserReactionsForTutorials(
      List<String> tutorialIds) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return {};

    final Map<String, String> result = {};
    for (final id in tutorialIds) {
      try {
        final doc = await _database
            .collection('tutorials')
            .doc(id)
            .collection('reactions')
            .doc(uid)
            .get();
        if (doc.exists) {
          final reaction = (doc.data()?['reaction'] as String?) ?? '';
          if (reaction.isNotEmpty) result[id] = reaction;
        }
      } catch (_) {}
    }
    return result;
  }
}
