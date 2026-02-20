class RoadmapTask {
  final String subject;
  final String task;
  final String difficulty;
  final String type;

  const RoadmapTask({
    required this.subject,
    required this.task,
    required this.difficulty,
    required this.type,
  });

  factory RoadmapTask.fromJson(Map<String, dynamic> json) => RoadmapTask(
    subject: json['subject'] as String? ?? '',
    task: json['task'] as String? ?? '',
    difficulty: json['difficulty'] as String? ?? 'Medium',
    type: json['type'] as String? ?? 'study',
  );

  Map<String, dynamic> toJson() => {
    'subject': subject,
    'task': task,
    'difficulty': difficulty,
    'type': type,
  };
}

class RoadmapModel {
  final String userId;
  final Map<String, List<RoadmapTask>> weeks;
  final DateTime generatedAt;

  const RoadmapModel({
    required this.userId,
    required this.weeks,
    required this.generatedAt,
  });

  factory RoadmapModel.fromJson(Map<String, dynamic> json) {
    final weeksJson = json['weeks'] as Map<String, dynamic>? ?? {};
    final weeks = <String, List<RoadmapTask>>{};
    weeksJson.forEach((key, value) {
      if (value is List) {
        weeks[key] = value
            .map((t) => RoadmapTask.fromJson(t as Map<String, dynamic>))
            .toList();
      }
    });
    return RoadmapModel(
      userId: json['user_id'] as String,
      weeks: weeks,
      generatedAt: DateTime.parse(json['generated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'weeks': weeks.map((k, v) => MapEntry(k, v.map((t) => t.toJson()).toList())),
    'generated_at': generatedAt.toIso8601String(),
  };

  List<String> get sortedWeekKeys {
    final keys = weeks.keys.toList();
    keys.sort((a, b) {
      final numA = int.tryParse(a.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      final numB = int.tryParse(b.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      return numA.compareTo(numB);
    });
    return keys;
  }
}
