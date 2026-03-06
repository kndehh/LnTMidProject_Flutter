import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/stepEntry.dart';
import 'models/waterEntry.dart';
import 'screens/homeScreen.dart';
import 'screens/stepsTrackerScreen.dart';
import 'screens/waterIntakeScreen.dart';
import 'theme/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkNavy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.purple,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  final List<StepEntry> _stepEntries = [];
  final List<WaterEntry> _waterEntries = [];
  late AnimationController _pageController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _pageController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pageController, curve: Curves.easeInOut),
    );
    _pageController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onDataChanged() {
    setState(() {});
  }

  void _onTabTapped(int index) {
    if (index != _currentIndex) {
      _pageController.reverse().then((_) {
        setState(() => _currentIndex = index);
        _pageController.forward();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        stepEntries: _stepEntries,
        waterEntries: _waterEntries,
      ),
      StepsTrackerScreen(
        entries: _stepEntries,
        onDataChanged: _onDataChanged,
      ),
      WaterIntakeScreen(
        entries: _waterEntries,
        onDataChanged: _onDataChanged,
      ),
    ];

    return Container(
      decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: screens[_currentIndex],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.darkNavy,
            border: Border(
              top: BorderSide(
                color: AppColors.white.withAlpha(30),
                width: 1,
              ),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: Colors.white,
            unselectedItemColor: AppColors.white.withAlpha(120),
            selectedFontSize: 12,
            unselectedFontSize: 12,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_rounded),
                activeIcon: Icon(Icons.dashboard_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.directions_walk_rounded),
                activeIcon: Icon(Icons.directions_walk_rounded),
                label: 'Steps',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.water_drop_rounded),
                activeIcon: Icon(Icons.water_drop_rounded),
                label: 'Water',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
