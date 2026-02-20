class AppUtils {
  static String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static int xpToLevel(int totalXp) {
    return (totalXp / 100).floor() + 1;
  }

  static int xpForNextLevel(int totalXp) {
    final level = xpToLevel(totalXp);
    return level * 100;
  }

  static double levelProgress(int totalXp) {
    final xpInCurrentLevel = totalXp % 100;
    return xpInCurrentLevel / 100.0;
  }

  static String levelTitle(int level) {
    if (level < 3) return 'Seedling 🌱';
    if (level < 6) return 'Scholar 📚';
    if (level < 10) return 'Aspirant 🎯';
    if (level < 15) return 'Strategist 🧠';
    if (level < 20) return 'Champion 🏆';
    return 'UPSC Legend 🌟';
  }

  static String subjectEmoji(String subject) {
    switch (subject.toLowerCase()) {
      case 'polity': return '⚖️';
      case 'history': return '📜';
      case 'economy': return '📊';
      case 'geography': return '🗺️';
      case 'environment': return '🌿';
      case 'science': return '🔬';
      case 'current affairs': return '📰';
      default: return '📚';
    }
  }

  static String difficultyLabel(String d) {
    switch (d.toLowerCase()) {
      case 'easy': return 'Easy';
      case 'medium': return 'Medium';
      case 'hard': return 'Hard';
      default: return d;
    }
  }
}
