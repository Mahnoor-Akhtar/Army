import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'splash_screen.dart';
import 'login_screen.dart';
import 'home_navigation_shell.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light; // Default to light theme

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString('theme_preference');
      if (savedTheme != null) {
        setState(() {
          _themeMode = savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;
        });
      }
    } catch (_) {
      // SharedPreferences failsafe fallback
    }
  }

  Future<void> _toggleTheme() async {
    final newMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setState(() {
      _themeMode = newMode;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('theme_preference', newMode == ThemeMode.dark ? 'dark' : 'light');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Army Pakistan',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0C5A32),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0C5A32),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: AppWrapper(
        themeMode: _themeMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

enum AppState { splash, login, dashboard }

class AppWrapper extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const AppWrapper({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  AppState _appState = AppState.splash;

  @override
  Widget build(BuildContext context) {
    Widget activeScreen;
    final isDarkMode = widget.themeMode == ThemeMode.dark;
    
    switch (_appState) {
      case AppState.splash:
        activeScreen = SplashScreen(
          key: const ValueKey('splash'),
          onFinish: () {
            setState(() {
              _appState = AppState.login;
            });
          },
        );
        break;
      case AppState.login:
        activeScreen = LoginScreen(
          key: const ValueKey('login'),
          isDarkMode: isDarkMode,
          onToggleTheme: widget.onToggleTheme,
          onLoginSuccess: () {
            setState(() {
              _appState = AppState.dashboard;
            });
          },
        );
        break;
      case AppState.dashboard:
        activeScreen = HomeNavigationShell(
          key: const ValueKey('navigation_shell'),
          isDarkMode: isDarkMode,
          onToggleTheme: widget.onToggleTheme,
          onLogout: () {
            setState(() {
              _appState = AppState.login;
            });
          },
        );
        break;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 800),
      switchInCurve: Curves.easeIn,
      switchOutCurve: Curves.easeOut,
      child: activeScreen,
    );
  }
}


class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to the Official Army Pakistan App',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

