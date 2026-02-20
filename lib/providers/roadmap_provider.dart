import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/roadmap_model.dart';
import 'providers.dart';

final roadmapProvider = FutureProvider<RoadmapModel?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;

  final client = ref.watch(supabaseClientProvider);
  final data = await client
      .from('roadmaps')
      .select()
      .eq('user_id', user.id)
      .maybeSingle();

  if (data == null) return null;
  return RoadmapModel.fromJson(data as Map<String, dynamic>);
});
