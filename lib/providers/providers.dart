import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/diagnostic_repository.dart';
import '../data/repositories/gemini_repository.dart';
import '../data/repositories/daily_task_repository.dart';
import '../data/repositories/xp_repository.dart';
import '../data/repositories/chat_repository.dart';

// Supabase client singleton
final supabaseClientProvider = Provider<SupabaseClient>(
  (_) => Supabase.instance.client,
);

// Auth
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

// Auth state stream
final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

// Current user
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).value?.session?.user;
});

// Diagnostic
final diagnosticRepositoryProvider = Provider<DiagnosticRepository>(
  (ref) => DiagnosticRepository(ref.watch(supabaseClientProvider)),
);

// Gemini
final geminiRepositoryProvider = Provider<GeminiRepository>(
  (ref) => GeminiRepository(ref.watch(supabaseClientProvider)),
);

// Daily Tasks
final dailyTaskRepositoryProvider = Provider<DailyTaskRepository>(
  (ref) => DailyTaskRepository(ref.watch(supabaseClientProvider)),
);

// XP
final xpRepositoryProvider = Provider<XpRepository>(
  (ref) => XpRepository(ref.watch(supabaseClientProvider)),
);

// Chat
final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(supabaseClientProvider)),
);
