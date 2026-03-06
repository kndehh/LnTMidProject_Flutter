class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int color;
  final bool Function(int steps, double water, int streak) isUnlocked;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isUnlocked,
  });

  static List<Achievement> get allAchievements => [
        Achievement(
          id: 'first_steps',
          title: 'First Steps',
          description: 'Log your first steps entry',
          icon: '👣',
          color: 0xFF4ECDC4,
          isUnlocked: (steps, water, streak) => steps > 0,
        ),
        Achievement(
          id: 'hydration_hero',
          title: 'Hydration Hero',
          description: 'Log your first water intake',
          icon: '💧',
          color: 0xFF6B9CFF,
          isUnlocked: (steps, water, streak) => water > 0,
        ),
        Achievement(
          id: 'walker',
          title: 'Walker',
          description: 'Reach 10,000 total steps',
          icon: '🚶',
          color: 0xFF9290C3,
          isUnlocked: (steps, water, streak) => steps >= 10000,
        ),
        Achievement(
          id: 'runner',
          title: 'Runner',
          description: 'Reach 50,000 total steps',
          icon: '🏃',
          color: 0xFF44D62C,
          isUnlocked: (steps, water, streak) => steps >= 50000,
        ),
        Achievement(
          id: 'marathon',
          title: 'Marathon',
          description: 'Reach 100,000 total steps',
          icon: '🏃‍♂️',
          color: 0xFFFFC107,
          isUnlocked: (steps, water, streak) => steps >= 100000,
        ),
        Achievement(
          id: 'water_warrior',
          title: 'Water Warrior',
          description: 'Drink 20 liters total',
          icon: '🌊',
          color: 0xFF2196F3,
          isUnlocked: (steps, water, streak) => water >= 20,
        ),
        Achievement(
          id: 'streak_starter',
          title: 'Streak Starter',
          description: 'Maintain a 3-day streak',
          icon: '🔥',
          color: 0xFFFF6B35,
          isUnlocked: (steps, water, streak) => streak >= 3,
        ),
        Achievement(
          id: 'dedicated',
          title: 'Dedicated',
          description: 'Maintain a 7-day streak',
          icon: '⚡',
          color: 0xFFFF4081,
          isUnlocked: (steps, water, streak) => streak >= 7,
        ),
        Achievement(
          id: 'unstoppable',
          title: 'Unstoppable',
          description: 'Maintain a 30-day streak',
          icon: '💎',
          color: 0xFFD500F9,
          isUnlocked: (steps, water, streak) => streak >= 30,
        ),
        Achievement(
          id: 'champion',
          title: 'Champion',
          description: 'Reach 1000 XP',
          icon: '🏆',
          color: 0xFFFFD700,
          isUnlocked: (steps, water, streak) {
            int xp = (steps / 100).floor() + (water * 10).floor();
            return xp >= 1000;
          },
        ),
      ];

  static List<Achievement> getUnlockedAchievements(int totalSteps, double totalWater, int streak) {
    return allAchievements.where((a) => a.isUnlocked(totalSteps, totalWater, streak)).toList();
  }

  static int getUnlockedCount(int totalSteps, double totalWater, int streak) {
    return getUnlockedAchievements(totalSteps, totalWater, streak).length;
  }
}
