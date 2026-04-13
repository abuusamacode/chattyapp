import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks whether the user is currently in the signup flow.
/// Used to prevent AuthGate from logging out the user when they are authenticated
/// but don't have a user profile yet.
final isSigningUpProvider = StateProvider<bool>((ref) => false);
