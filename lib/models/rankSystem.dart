class RankSystem {
  static const List<Rank> ranks = [
    Rank(name: 'Beginner', level: 1, xpRequired: 0, icon: '🌱', color: 0xFF9290C3),
    Rank(name: 'Walker', level: 2, xpRequired: 100, icon: '🚶', color: 0xFF6B9CFF),
    Rank(name: 'Jogger', level: 3, xpRequired: 300, icon: '🏃', color: 0xFF4ECDC4),
    Rank(name: 'Runner', level: 4, xpRequired: 600, icon: '🏃‍♂️', color: 0xFF44D62C),
    Rank(name: 'Athlete', level: 5, xpRequired: 1000, icon: '💪', color: 0xFFFFC107),
    Rank(name: 'Champion', level: 6, xpRequired: 1500, icon: '🏆', color: 0xFFFF6B35),
    Rank(name: 'Legend', level: 7, xpRequired: 2500, icon: '⭐', color: 0xFFFF1744),
    Rank(name: 'Master', level: 8, xpRequired: 4000, icon: '👑', color: 0xFFD500F9),
    Rank(name: 'Immortal', level: 9, xpRequired: 6000, icon: '🔥', color: 0xFFFF4081),
    Rank(name: 'God', level: 10, xpRequired: 10000, icon: '✨', color: 0xFFFFD700),
  ];

  static int calculateXP(int totalSteps, double totalWater) {
    // 1 XP per 100 steps
    int stepsXP = (totalSteps / 100).floor();
    // 10 XP per liter
    int waterXP = (totalWater * 10).floor();
    return stepsXP + waterXP;
  }

  static Rank getRankFromXP(int xp) {
    for (int i = ranks.length - 1; i >= 0; i--) {
      if (xp >= ranks[i].xpRequired) {
        return ranks[i];
      }
    }
    return ranks[0];
  }

  static int getXPForNextRank(int currentXP) {
    final currentRank = getRankFromXP(currentXP);
    final nextRankIndex = ranks.indexOf(currentRank) + 1;
    if (nextRankIndex >= ranks.length) {
      return currentRank.xpRequired; // Max rank reached
    }
    return ranks[nextRankIndex].xpRequired;
  }

  static double getProgressToNextRank(int currentXP) {
    final currentRank = getRankFromXP(currentXP);
    final nextRankXP = getXPForNextRank(currentXP);
    if (currentXP >= nextRankXP && currentRank == ranks.last) {
      return 1.0; // Max rank
    }
    final previousRankXP = currentRank.xpRequired;
    final progress = (currentXP - previousRankXP) / (nextRankXP - previousRankXP);
    return progress.clamp(0.0, 1.0);
  }
}

class Rank {
  final String name;
  final int level;
  final int xpRequired;
  final String icon;
  final int color;

  const Rank({
    required this.name,
    required this.level,
    required this.xpRequired,
    required this.icon,
    required this.color,
  });
}
