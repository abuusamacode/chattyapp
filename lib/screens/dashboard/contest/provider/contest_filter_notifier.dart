import 'package:flutter_riverpod/flutter_riverpod.dart';
final selectedContestFilterNotifier = StateProvider<String>((ref) {
  return "Upcoming";
});

final selectedContestTypeNotifier = StateProvider<String>((ref) {
  return "Daily";
});