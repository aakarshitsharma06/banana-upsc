import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/gemini_constants.dart';
import '../models/roadmap_model.dart';
import '../models/diagnostic_model.dart';

class GeminiRepository {
  final SupabaseClient _client;
  late final GenerativeModel _model;

  GeminiRepository(this._client) {
    _model = GenerativeModel(
      model: GeminiConstants.model,
      apiKey: GeminiConstants.apiKey,
    );
  }

  Future<RoadmapModel> generateRoadmap({
    required String userId,
    required String graduation,
    required String optional,
    required String stage,
    required List<DiagnosticModel> diagnostics,
  }) async {
    final strengths = <String, int>{};
    for (final d in diagnostics) {
      strengths[d.subject.toLowerCase()] = d.accuracy.round();
    }

    final inputJson = jsonEncode({
      'graduation': graduation,
      'optional': optional,
      'stage': stage,
      'strengths': strengths,
    });

    final prompt = '''
${GeminiConstants.roadmapSystemPrompt}

Aspirant Profile:
$inputJson

Generate a 12-week personalized UPSC roadmap. Return ONLY valid JSON, no markdown code blocks.
''';

    final content = [Content.text(prompt)];
    final response = await _model.generateContent(content);
    final text = response.text ?? '{}';

    // Clean potential markdown wrapping
    final cleanText = text
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    Map<String, dynamic> parsed;
    try {
      parsed = jsonDecode(cleanText) as Map<String, dynamic>;
    } catch (e) {
      // Fallback: extract JSON object from text
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(cleanText);
      if (jsonMatch != null) {
        parsed = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;
      } else {
        parsed = {};
      }
    }

    final roadmap = RoadmapModel(
      userId: userId,
      weeks: parsed.map((k, v) => MapEntry(
        k,
        (v as List).map((t) => RoadmapTask.fromJson(t as Map<String, dynamic>)).toList(),
      )),
      generatedAt: DateTime.now(),
    );

    // Store in Supabase
    await _client.from('roadmaps').upsert({
      'user_id': userId,
      'weeks': roadmap.weeks.map((k, v) => MapEntry(k, v.map((t) => t.toJson()).toList())),
      'generated_at': roadmap.generatedAt.toIso8601String(),
    });

    return roadmap;
  }

  Future<String> sendMentorMessage({
    required String message,
    required String userContext,
    required List<Map<String, String>> history,
  }) async {
    final systemPrompt = '''
${GeminiConstants.mentorSystemPrompt}

User Context:
$userContext
''';

    final contents = <Content>[
      Content.text(systemPrompt),
      ...history.map((m) => m['role'] == 'user'
          ? Content.text(m['content']!)
          : Content.model([TextPart(m['content']!)])),
      Content.text(message),
    ];

    final response = await _model.generateContent(contents);
    return response.text ?? 'I apologize, I could not generate a response right now.';
  }
}
