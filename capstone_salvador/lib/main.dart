import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'models/dummy_evaluations.dart';
import 'screens/feedback_screen.dart';
import 'screens/ratings_summary_screen.dart';
import 'services/feedback_repository.dart';
import 'services/firebase_options.dart';
import 'services/firestore_feedback_repository.dart';
import 'services/in_memory_feedback_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppBootstrap());
}

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late final _firebaseOptions = FirebaseOptionsConfig.currentPlatformOptions();
  late final Future<FeedbackRepository> _repository = _initializeFirebase();

  Future<FeedbackRepository> _initializeFirebase() async {
    final options = _firebaseOptions;
    if (options == null) {
      return InMemoryFeedbackRepository();
    }

    await Firebase.initializeApp(options: options);
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
    return FirestoreFeedbackRepository(
      firestore: FirebaseFirestore.instance,
      auth: auth,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FeedbackRepository>(
      future: _repository,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            title: 'Firebase Setup Required',
            theme: _appTheme(),
            home: _FirebaseSetupScreen(error: snapshot.error.toString()),
          );
        }
        if (!snapshot.hasData) {
          return MaterialApp(
            title: 'Student Feedback',
            theme: _appTheme(),
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        return StudentFeedbackApp(repository: snapshot.data!);
      },
    );
  }
}

class StudentFeedbackApp extends StatefulWidget {
  const StudentFeedbackApp({super.key, required this.repository});

  final FeedbackRepository repository;

  @override
  State<StudentFeedbackApp> createState() => _StudentFeedbackAppState();
}

class _StudentFeedbackAppState extends State<StudentFeedbackApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Feedback',
      theme: _appTheme(),
      darkTheme: _appTheme(brightness: Brightness.dark),
      themeMode: _themeMode,
      home: MainNavigation(
        repository: widget.repository,
        onThemeToggle: _toggleTheme,
      ),
    );
  }
}

ThemeData _appTheme({Brightness brightness = Brightness.light}) {
  const lightBackground = Color(0xFFF4F7FA);
  const lightInk = Color(0xFF17324D);
  const darkBackground = Color(0xFF14212B);
  const darkSurface = Color(0xFF233744);
  const darkInk = Color(0xFFE8F0F6);
  final isDark = brightness == Brightness.dark;
  final background = isDark ? darkBackground : lightBackground;
  final panelSurface = isDark ? darkSurface : Colors.white;
  final ink = isDark ? darkInk : lightInk;
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF3E89B5),
        brightness: brightness,
      ).copyWith(
        primary: isDark ? const Color(0xFF4F9AC2) : const Color(0xFF28688F),
        onPrimary: Colors.white,
        primaryContainer: isDark ? darkSurface : const Color(0xFFE5F1F7),
        onPrimaryContainer: ink,
        tertiaryContainer: panelSurface,
        onTertiaryContainer: ink,
        surface: background,
        onSurface: ink,
        onSurfaceVariant: isDark
            ? const Color(0xFFB8C8D4)
            : const Color(0xFF3D5872),
        surfaceContainerLowest: panelSurface,
        surfaceContainerLow: panelSurface,
        surfaceContainer: panelSurface,
        surfaceContainerHigh: panelSurface,
        surfaceContainerHighest: panelSurface,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: background,
    textTheme: Typography.material2021().black.apply(
      bodyColor: ink,
      displayColor: ink,
    ),
    appBarTheme: AppBarTheme(backgroundColor: background, foregroundColor: ink),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: background,
      indicatorColor: isDark
          ? const Color(0xFF38596E)
          : const Color(0xFF6FB7D8),
    ),
    cardTheme: CardThemeData(
      color: panelSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  );
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({
    super.key,
    required this.repository,
    required this.onThemeToggle,
  });

  final FeedbackRepository repository;
  final VoidCallback onThemeToggle;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final List<Evaluation> _evaluations = buildDummyEvaluations();
  final PageController _pageController = PageController();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      FeedbackScreen(
        evaluations: _evaluations,
        repository: widget.repository,
        onThemeToggle: widget.onThemeToggle,
      ),
      RatingsSummaryScreen(
        evaluations: _evaluations,
        repository: widget.repository,
        onThemeToggle: widget.onThemeToggle,
      ),
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var index = 0; index < pages.length; index++)
            TickerMode(enabled: index == _selectedIndex, child: pages[index]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (index == _selectedIndex) return;
          setState(() => _selectedIndex = index);
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOutCubic,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.edit_outlined),
            selectedIcon: Icon(Icons.edit),
            label: 'Evaluate',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Ratings',
          ),
        ],
      ),
    );
  }
}

class _FirebaseSetupScreen extends StatelessWidget {
  const _FirebaseSetupScreen({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firebase setup required')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 56),
              const SizedBox(height: 16),
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              const Text(
                'Create a Firebase project, enable Anonymous sign-in and '
                'Cloud Firestore, deploy firestore.rules, then run the app '
                'with the Firebase --dart-define values listed in README.md.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
