import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider to manage the "active only" filter state
final activeOnlyFilterProvider = StateProvider<bool>((ref) => true);

/// Provider to manage the "alphabetical sort" filter state
final alphabeticalSortProvider = StateProvider<bool>((ref) => false);
