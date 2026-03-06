import 'package:flutter/material.dart';
import '../models/stepEntry.dart';
import '../models/waterEntry.dart';
import '../models/rankSystem.dart';
import '../models/achievement.dart';
import '../models/streakTracker.dart';
import '../theme/app_colors.dart';

class HomeScreen extends StatefulWidget {
  final List<StepEntry> stepEntries;
  final List<WaterEntry> waterEntries;

  const HomeScreen({
    super.key,
    required this.stepEntries,
    required this.waterEntries,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get totalSteps =>
      widget.stepEntries.fold(0, (sum, entry) => sum + entry.steps);

  double get totalWater =>
      widget.waterEntries.fold(0.0, (sum, entry) => sum + entry.liters);

  int get currentXP => RankSystem.calculateXP(totalSteps, totalWater);

  Rank get currentRank => RankSystem.getRankFromXP(currentXP);

  int get streak {
    final stepDates = widget.stepEntries.map((e) => e.date).toList();
    final waterDates = widget.waterEntries.map((e) => e.date).toList();
    final allDates = {...stepDates, ...waterDates}.toList();
    return StreakTracker.calculateStreak(allDates);
  }

  List<Achievement> get unlockedAchievements =>
      Achievement.getUnlockedAchievements(totalSteps, totalWater, streak);

  @override
  Widget build(BuildContext context) {
    final progress = RankSystem.getProgressToNextRank(currentXP);
    final nextRankXP = RankSystem.getXPForNextRank(currentXP);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              _buildRankCard(progress, nextRankXP),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(child: _buildStreakCard()),
                  const SizedBox(width: 12),
                  Expanded(child: _buildXPCard()),
                ],
              ),
              const SizedBox(height: 20),
              _buildAchievementsSection(),
              const SizedBox(height: 20),
              Text(
                '📊 Your Stats',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.directions_walk_rounded,
                      label: 'Total Steps',
                      value: _formatNumber(totalSteps),
                      gradient: const LinearGradient(colors: [AppColors.white, AppColors.white70]),
                      light: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTodayWaterCard(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.calendar_today_rounded,
                      label: 'Days Tracked',
                      value: '${widget.stepEntries.length}',
                      gradient: const LinearGradient(colors: [AppColors.white, AppColors.white70]),
                      small: true,
                      light: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.trending_up_rounded,
                      label: 'Activities',
                      value: '${widget.stepEntries.length + widget.waterEntries.length}',
                      gradient: const LinearGradient(colors: [AppColors.white, AppColors.white70]),
                      small: true,
                      light: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              if (widget.stepEntries.isNotEmpty || widget.waterEntries.isNotEmpty) ...[
                Text(
                  '⚡ Recent Activity',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                ...widget.stepEntries
                    .reversed
                    .take(2)
                    .map((e) => _buildRecentItem(
                          Icons.directions_walk_rounded,
                          '${_formatNumber(e.steps)} steps',
                          _formatDate(e.date),
                          e.category,
                        )),
                ...widget.waterEntries
                    .reversed
                    .take(2)
                    .map((e) => _buildRecentItem(
                          Icons.water_drop_rounded,
                          '${e.liters.toStringAsFixed(1)}L water',
                          _formatDate(e.date),
                          e.category,
                        )),
              ] else
                _buildEmptyState(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRankCard(double progress, int nextRankXP) {
    final recentSteps = widget.stepEntries.reversed.take(7).map((e) => e.steps).toList().reversed.toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(60),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Jogging',
            style: TextStyle(
              color: AppColors.white.withAlpha(220),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 160,
                height: 160,
                child: CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 8,
                  backgroundColor: AppColors.white.withAlpha(30),
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.orange),
                ),
              ),
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [AppColors.pink.withAlpha(180), AppColors.lightBlue.withAlpha(180)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.pink.withAlpha(40),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(totalSteps > 0) ? totalSteps : 0}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'steps',
                        style: TextStyle(
                          color: AppColors.white.withAlpha(200),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
              const SizedBox(width: 18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _miniStatRow(Icons.local_fire_department_rounded, '${(totalSteps/1000).toStringAsFixed(1)} km', 'Distance'),
                  const SizedBox(height: 8),
                  _miniStatRow(Icons.whatshot_rounded, '${(totalSteps/1000 * 60 / 100).toStringAsFixed(0)} kcal', 'Est. Burn'),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 80,
            child: _SparklineChart(
              data: recentSteps.isEmpty ? [0, 0, 0, 0, 0, 0, 0] : recentSteps,
              lineColor: AppColors.orange,
              fillColor: AppColors.orange.withAlpha(30),
            ),
          ),

          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Weekly trend',
                style: TextStyle(color: AppColors.white70, fontSize: 12),
              ),
              const SizedBox(width: 10),
              _chipInfo('${(totalSteps / 7).round()} avg/day'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF4081)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B35).withAlpha(80),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            StreakTracker.getStreakEmoji(streak),
            style: const TextStyle(fontSize: 32),
          ),
          const SizedBox(height: 8),
          Text(
            '$streak',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            'Day Streak',
            style: TextStyle(
              color: Colors.white.withAlpha(200),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildXPCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD500F9), Color(0xFF9C27B0)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD500F9).withAlpha(80),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            '✨',
            style: TextStyle(fontSize: 32),
          ),
          const SizedBox(height: 8),
          Text(
            '$currentXP',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            'Total XP',
            style: TextStyle(
              color: Colors.white.withAlpha(200),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStatRow(IconData icon, String value, String label) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.white.withAlpha(20),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: AppColors.white70),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: AppColors.white.withAlpha(200),
                fontSize: 11,
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _chipInfo(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  double _waterFor(Duration range) {
    final now = DateTime.now();
    if (range.inDays == 0) {
      return widget.waterEntries
          .where((e) => e.date.year == now.year && e.date.month == now.month && e.date.day == now.day)
          .fold(0.0, (s, e) => s + e.liters);
    }
    final cutoff = now.subtract(range);
    return widget.waterEntries.where((e) => e.date.isAfter(cutoff)).fold(0.0, (s, e) => s + e.liters);
  }

  Widget _buildTodayWaterCard() {
    final todayWater = _waterFor(const Duration(days: 0));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.white, AppColors.white70]),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.black.withAlpha(10), blurRadius: 15, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.water_drop_rounded, color: AppColors.navy, size: 28),
          const SizedBox(height: 14),
          Text(
            '${todayWater.toStringAsFixed(1)}L',
            style: TextStyle(color: AppColors.navy, fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text('Today\'s Water', style: TextStyle(color: AppColors.gray, fontSize: 12)),
        ],
      ),
    );
  }



  Widget _buildAchievementsSection() {
    final total = Achievement.allAchievements.length;
    final unlocked = unlockedAchievements.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '🏆 Achievements',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$unlocked / $total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: Achievement.allAchievements.length,
            itemBuilder: (context, index) {
              final achievement = Achievement.allAchievements[index];
              final isUnlocked = unlockedAchievements.contains(achievement);
              return _buildAchievementBadge(achievement, isUnlocked);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementBadge(Achievement achievement, bool unlocked) {
    return Container(
      width: 90,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: unlocked
                  ? LinearGradient(
                      colors: [
                        Color(achievement.color),
                        Color(achievement.color).withAlpha(180),
                      ],
                    )
                  : LinearGradient(
                      colors: [
                        AppColors.purple.withAlpha(60),
                        AppColors.navy,
                      ],
                    ),
              shape: BoxShape.circle,
              border: Border.all(
                color: unlocked
                    ? Color(achievement.color).withAlpha(150)
                    : AppColors.purple.withAlpha(80),
                width: 3,
              ),
              boxShadow: unlocked
                  ? [
                      BoxShadow(
                        color: Color(achievement.color).withAlpha(80),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                achievement.icon,
                style: TextStyle(
                  fontSize: 30,
                  color: unlocked ? null : Colors.grey.withAlpha(100),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            achievement.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: unlocked ? AppColors.white : AppColors.white54,
              fontSize: 11,
              fontWeight: unlocked ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Gradient gradient,
    bool small = false,
    bool light = false,
  }) {
    final iconColor = light ? AppColors.navy : AppColors.white;
    final textColor = light ? AppColors.navy : AppColors.white;
    final subtitleColor = light ? AppColors.gray : AppColors.white.withAlpha(180);

    return Container(
      padding: EdgeInsets.all(small ? 16 : 20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: light ? AppColors.black.withAlpha(10) : AppColors.purple.withAlpha(60),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: small ? 24 : 28),
          SizedBox(height: small ? 10 : 14),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: small ? 22 : 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: subtitleColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildRecentItem(
      IconData icon, String title, String date, String category) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.navy.withAlpha(180),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.purple.withAlpha(40)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.lavender, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                Text(date,
                    style:
                        TextStyle(color: AppColors.white54, fontSize: 12)),
              ],
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.categoryColor(category),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.navy.withAlpha(120),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.purple.withAlpha(40)),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.fitness_center_rounded,
                color: AppColors.white, size: 48),
            const SizedBox(height: 12),
            Text(
              'No data yet',
              style: TextStyle(
                color: AppColors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Start tracking your steps and water intake!',
              style: TextStyle(color: AppColors.white54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}k';
    }
    return n.toString();
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}


class _SparklineChart extends StatelessWidget {
  final List<int> data;
  final Color lineColor;
  final Color fillColor;

  const _SparklineChart({required this.data, required this.lineColor, required this.fillColor});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SparklinePainter(data: data, lineColor: lineColor, fillColor: fillColor),
      size: Size.infinite,
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<int> data;
  final Color lineColor;
  final Color fillColor;

  _SparklinePainter({required this.data, required this.lineColor, required this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = lineColor..strokeWidth = 2..style = PaintingStyle.stroke..isAntiAlias = true;
    final fillPaint = Paint()..color = fillColor..style = PaintingStyle.fill..isAntiAlias = true;

    final maxVal = (data.isEmpty) ? 1 : data.reduce((a, b) => a > b ? a : b).toDouble();
    final minVal = (data.isEmpty) ? 0 : data.reduce((a, b) => a < b ? a : b).toDouble();
    final span = maxVal - minVal == 0 ? 1 : maxVal - minVal;

    final points = <Offset>[];
    for (var i = 0; i < data.length; i++) {
      final dx = (i / (data.length - 1)) * size.width;
      final normalized = (data[i] - minVal) / span;
      final dy = size.height - (normalized * size.height);
      points.add(Offset(dx, dy));
    }

    if (points.isEmpty) return;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) { path.lineTo(points[i].dx, points[i].dy); }

    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(fillPath, fillPaint);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _PulsingCard extends StatefulWidget {
  final Widget child;

  const _PulsingCard({required this.child});

  @override
  State<_PulsingCard> createState() => _PulsingCardState();
}

class _PulsingCardState extends State<_PulsingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
