import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/app_models.dart';
import 'providers.dart';

final xpProvider = FutureProvider<UserXpModel?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final repo = ref.watch(xpRepositoryProvider);
  await repo.ensureUserXpExists(user.id);
  return repo.getUserXp(user.id);
});
