class DailyTaskModel {
  final String id;
  final String userId;
  final String date;
  final String taskTitle;
  final String taskType;
  final String subject;
  final bool completed;
  final int xpValue;

  const DailyTaskModel({
    required this.id,
    required this.userId,
    required this.date,
    required this.taskTitle,
    required this.taskType,
    required this.subject,
    required this.completed,
    required this.xpValue,
  });

  factory DailyTaskModel.fromJson(Map<String, dynamic> json) => DailyTaskModel(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    date: json['date'] as String,
    taskTitle: json['task_title'] as String,
    taskType: json['task_type'] as String? ?? 'study',
    subject: json['subject'] as String? ?? 'General',
    completed: json['completed'] as bool? ?? false,
    xpValue: json['xp_value'] as int? ?? 10,
  );

  DailyTaskModel copyWith({bool? completed}) => DailyTaskModel(
    id: id,
    userId: userId,
    date: date,
    taskTitle: taskTitle,
    taskType: taskType,
    subject: subject,
    completed: completed ?? this.completed,
    xpValue: xpValue,
  );
}

class UserXpModel {
  final String userId;
  final int totalXp;
  final int level;
  final int streakDays;
  final String? lastActiveDate;
  final List<String> badges;

  const UserXpModel({
    required this.userId,
    required this.totalXp,
    required this.level,
    required this.streakDays,
    this.lastActiveDate,
    required this.badges,
  });

  factory UserXpModel.fromJson(Map<String, dynamic> json) => UserXpModel(
    userId: json['user_id'] as String,
    totalXp: json['total_xp'] as int? ?? 0,
    level: json['level'] as int? ?? 1,
    streakDays: json['streak_days'] as int? ?? 0,
    lastActiveDate: json['last_active_date'] as String?,
    badges: List<String>.from(json['badges'] as List? ?? []),
  );
}

class ChatMessage {
  final String id;
  final String userId;
  final String role;
  final String content;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.userId,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    role: json['role'] as String,
    content: json['content'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  bool get isUser => role == 'user';
}
