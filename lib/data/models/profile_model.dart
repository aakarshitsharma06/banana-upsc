class ProfileModel {
  final String id;
  final String name;
  final String email;
  final String? graduationBackground;
  final String? optionalSubject;
  final String? attemptStage;
  final int? targetYear;
  final int? attemptNumber;
  final bool onboardingComplete;
  final DateTime createdAt;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.graduationBackground,
    this.optionalSubject,
    this.attemptStage,
    this.targetYear,
    this.attemptNumber,
    this.onboardingComplete = false,
    required this.createdAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    graduationBackground: json['graduation_background'] as String?,
    optionalSubject: json['optional_subject'] as String?,
    attemptStage: json['attempt_stage'] as String?,
    targetYear: json['target_year'] as int?,
    attemptNumber: json['attempt_number'] as int?,
    onboardingComplete: json['onboarding_complete'] as bool? ?? false,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'graduation_background': graduationBackground,
    'optional_subject': optionalSubject,
    'attempt_stage': attemptStage,
    'target_year': targetYear,
    'attempt_number': attemptNumber,
    'onboarding_complete': onboardingComplete,
    'created_at': createdAt.toIso8601String(),
  };

  ProfileModel copyWith({
    String? name,
    String? email,
    String? graduationBackground,
    String? optionalSubject,
    String? attemptStage,
    int? targetYear,
    int? attemptNumber,
    bool? onboardingComplete,
  }) =>
      ProfileModel(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        graduationBackground: graduationBackground ?? this.graduationBackground,
        optionalSubject: optionalSubject ?? this.optionalSubject,
        attemptStage: attemptStage ?? this.attemptStage,
        targetYear: targetYear ?? this.targetYear,
        attemptNumber: attemptNumber ?? this.attemptNumber,
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
        createdAt: createdAt,
      );
}
