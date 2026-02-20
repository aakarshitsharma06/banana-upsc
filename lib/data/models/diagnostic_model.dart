class DiagnosticResult {
  final String userId;
  final String subject;
  final double accuracy;
  final int timeTaken;

  const DiagnosticResult({
    required this.userId,
    required this.subject,
    required this.accuracy,
    required this.timeTaken,
  });

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'subject': subject,
    'accuracy': accuracy,
    'time_taken': timeTaken,
  };
}

class DiagnosticModel {
  final String subject;
  final double accuracy;
  final int timeTaken;
  final DateTime createdAt;

  const DiagnosticModel({
    required this.subject,
    required this.accuracy,
    required this.timeTaken,
    required this.createdAt,
  });

  factory DiagnosticModel.fromJson(Map<String, dynamic> json) => DiagnosticModel(
    subject: json['subject'] as String,
    accuracy: (json['accuracy'] as num).toDouble(),
    timeTaken: json['time_taken'] as int,
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}
