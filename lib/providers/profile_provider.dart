import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/profile_model.dart';
import 'providers.dart';

final profileProvider = FutureProvider<ProfileModel?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(authRepositoryProvider).getProfile(user.id);
});
