import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/waterEntry.dart';
import '../theme/app_colors.dart';

class WaterIntakeScreen extends StatefulWidget {
  final List<WaterEntry> entries;
  final VoidCallback onDataChanged;

  const WaterIntakeScreen({
    super.key,
    required this.entries,
    required this.onDataChanged,
  });

  @override
  State<WaterIntakeScreen> createState() => _WaterIntakeScreenState();
}

class _WaterIntakeScreenState extends State<WaterIntakeScreen>
    with TickerProviderStateMixin {
  final _litersController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  late AnimationController _listAnimationController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _listAnimationController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _litersController.dispose();
    _listAnimationController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.lavender,
              surface: AppColors.navy,
              onSurface: AppColors.white,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.darkNavy,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        // if there's already an entry for this date, preload its value
        WaterEntry? existing;
        try {
          existing = widget.entries.firstWhere((e) =>
              e.date.year == picked.year &&
              e.date.month == picked.month &&
              e.date.day == picked.day);
        } catch (_) {
          existing = null;
        }
        if (existing != null) {
          _litersController.text = existing.liters.toStringAsFixed(1);
        } else {
          _litersController.clear();
        }
      });
    }
  }

  void _addEntry() {
    final liters = double.tryParse(_litersController.text);
    if (liters == null || liters < 0) {
      _showSnackBar('Please enter a valid amount in liters', isError: true);
      return;
    }

    final existingIndex = widget.entries.indexWhere((e) =>
        e.date.year == _selectedDate.year &&
        e.date.month == _selectedDate.month &&
        e.date.day == _selectedDate.day);

    if (existingIndex != -1) {
      // update existing entry instead of adding
      setState(() {
        widget.entries[existingIndex].liters = liters;
        widget.entries.sort((a, b) => a.date.compareTo(b.date));
        _litersController.clear();
      });
      widget.onDataChanged();
      _showSnackBar('💧 Water intake updated for selected date!');
      _listAnimationController.reset();
      _listAnimationController.forward();
      return;
    }

    // Calculate XP earned (10 XP per liter)
    final xpEarned = (liters * 10).floor();

    setState(() {
      widget.entries.add(WaterEntry(
        date: DateTime(
            _selectedDate.year, _selectedDate.month, _selectedDate.day),
        liters: liters,
      ));
      widget.entries.sort((a, b) => a.date.compareTo(b.date));
      _litersController.clear();
    });
    widget.onDataChanged();
    _showSnackBar('💧 +$xpEarned XP! Water intake added!');
    
    // Trigger re-animation
    _listAnimationController.reset();
    _listAnimationController.forward();

    // Show celebration for good hydration
    if (liters >= 2.0) {
      _showCelebration();
    }
  }

  void _showCelebration() {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      builder: (context) => const WaterCelebrationOverlay(),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.bad : AppColors.purple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            'Water Intake',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Track your daily water consumption',
            style: TextStyle(color: AppColors.white54, fontSize: 14),
          ),
          const SizedBox(height: 24),

          // Add Entry Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.purple.withAlpha(60)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add New Entry',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),

                // Date Picker
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.darkNavy.withAlpha(180),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: AppColors.purple.withAlpha(80)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            color: AppColors.white, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          _formatDate(_selectedDate),
                          style: const TextStyle(
                              color: AppColors.white, fontSize: 15),
                        ),
                        const Spacer(),
                        Icon(Icons.arrow_drop_down,
                            color: AppColors.white70),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Liters Input
                TextField(
                  controller: _litersController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  style: const TextStyle(color: AppColors.white),
                  decoration: InputDecoration(
                    hintText: 'Enter amount in liters',
                    hintStyle: TextStyle(color: AppColors.white54),
                    prefixIcon: const Icon(Icons.water_drop_rounded,
                        color: AppColors.white),
                    suffixText: 'L',
                    suffixStyle:
                        TextStyle(color: AppColors.white, fontSize: 16),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: AppColors.purple.withAlpha(80)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.lavender),
                    ),
                    filled: true,
                    fillColor: AppColors.darkNavy.withAlpha(180),
                  ),
                ),
                const SizedBox(height: 16),

                // Add Button
                SizedBox(
                  width: double.infinity,
                  child: _AnimatedButton(
                    onPressed: _addEntry,
                    child: const Text(
                      'Add Water Intake',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Legend
          Row(
            children: [
              _buildLegendItem('Bad', '< 1.5 L', AppColors.bad),
              const SizedBox(width: 12),
              _buildLegendItem('Average', '1.5 - 2 L', AppColors.average),
              const SizedBox(width: 12),
              _buildLegendItem('Good', '> 2 L', AppColors.good),
            ],
          ),
          const SizedBox(height: 20),

          // Entries List
          Text(
            'Your Entries (${widget.entries.length})',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),

          if (widget.entries.isEmpty)
            _buildEmptyList()
          else
            ...widget.entries.reversed.toList().asMap().entries.map((entry) {
              final index = entry.key;
              final waterEntry = entry.value;
              return _AnimatedWaterCard(
                key: ValueKey(waterEntry.date),
                index: index,
                child: _buildEntryCard(waterEntry),
              );
            }),

          const SizedBox(height: 20),
        ],
      ),
      ),
    );
  }

  Widget _buildLegendItem(String label, String range, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Column(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w600)),
            Text(range,
                style: TextStyle(color: AppColors.white54, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryCard(WaterEntry entry) {
    final catColor = AppColors.categoryColor(entry.category);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.purple.withAlpha(50)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 50,
            decoration: BoxDecoration(
              color: catColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.purple.withAlpha(40),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.water_drop_rounded,
                color: AppColors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entry.liters.toStringAsFixed(1)} Liters',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(entry.date),
                  style: TextStyle(color: AppColors.white54, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: catColor.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              entry.category,
              style: TextStyle(
                  color: catColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyList() {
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
            Icon(Icons.water_drop_rounded, color: AppColors.white, size: 48),
            const SizedBox(height: 12),
            Text(
              'No water intake recorded yet',
              style: TextStyle(
                  color: AppColors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              'Add your first entry above!',
              style: TextStyle(color: AppColors.white54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _AnimatedButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget child;

  const _AnimatedButton({required this.onPressed, required this.child});

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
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
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.white, AppColors.white70],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withAlpha(20),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: DefaultTextStyle(
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedWaterCard extends StatefulWidget {
  final int index;
  final Widget child;

  const _AnimatedWaterCard({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<_AnimatedWaterCard> createState() => _AnimatedWaterCardState();
}

class _AnimatedWaterCardState extends State<_AnimatedWaterCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 450 + (widget.index * 100)),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-0.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: widget.child,
        ),
      ),
    );
  }
}

class WaterCelebrationOverlay extends StatefulWidget {
  const WaterCelebrationOverlay({super.key});

  @override
  State<WaterCelebrationOverlay> createState() => _WaterCelebrationOverlayState();
}

class _WaterCelebrationOverlayState extends State<WaterCelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B9CFF), Color(0xFF2196F3)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2196F3).withAlpha(150),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '💧',
                      style: TextStyle(fontSize: 80),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'HYDRATED!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Well Done!',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
