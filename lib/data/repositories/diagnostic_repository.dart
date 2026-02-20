import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/diagnostic_model.dart';

class DiagnosticRepository {
  final SupabaseClient _client;
  DiagnosticRepository(this._client);

  Future<void> saveResults(List<DiagnosticResult> results) async {
    final data = results.map((r) => r.toJson()).toList();
    await _client.from('diagnostics').insert(data);
  }

  Future<List<DiagnosticModel>> getUserDiagnostics(String userId) async {
    final data = await _client
        .from('diagnostics')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (data as List)
        .map((json) => DiagnosticModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<bool> hasCompletedDiagnostic(String userId) async {
    final data = await _client
        .from('diagnostics')
        .select('id')
        .eq('user_id', userId)
        .limit(1);
    return (data as List).isNotEmpty;
  }

  Map<String, double> calculateSubjectAccuracies(List<DiagnosticModel> results) {
    final map = <String, double>{};
    final counts = <String, int>{};
    for (final r in results) {
      map[r.subject] = (map[r.subject] ?? 0) + r.accuracy;
      counts[r.subject] = (counts[r.subject] ?? 0) + 1;
    }
    return map.map((k, v) => MapEntry(k, v / counts[k]!));
  }
}
