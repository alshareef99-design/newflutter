import 'package:flutter/material.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeAnimationController;
  late Animation<double> _fadeAnimation;

  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _fadeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeAnimationController,
      curve: Curves.easeIn,
    ));

    // Start animations
    _fadeAnimationController.forward();

    // Start initialization process
    _initializeApp();
  }

  @override
  void dispose() {
    _fadeAnimationController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    try {
      // Simulate some initialization time
      await Future.delayed(const Duration(milliseconds: 2000));

      // Start fade animation
      _fadeAnimationController.forward();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });

        // Navigate to next screen after a short delay
        await Future.delayed(const Duration(milliseconds: 500));
        _navigateToNextScreen();
      }
    } catch (e) {
      debugPrint('Error during app initialization: $e');
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _navigateToNextScreen();
      }
    }
  }

  Future<void> _navigateToNextScreen() async {
    if (!mounted) return;

    final uiProvider = Provider.of<UiProvider>(context, listen: false);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: false);

    bool isLoggedIn = userProvider.currentUser != null;

    if (!uiProvider.isLangSet) {
      context.go('/language');
    } else if (!uiProvider.hasSeenOnboarding) {
      context.go('/onboarding');
    } else if (isLoggedIn) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context, listen: false);
    final localizations =
        AppLocalizations.of(context) ?? AppLocalizations(Locale('en'));

    return Scaffold(
      backgroundColor: uiProvider.isDarkMode ? Colors.black : Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo (no animation, no transform)
            Container(
              width: 150,
              height: 150,
              child: Hero(
                tag: 'logo_mini',
                child: Image.asset('assets/Images/logo_mini.png'),
              ),
            ),

            const SizedBox(height: 40),

            // App Name with Fade Animation
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                'LSC',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: uiProvider.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Subtitle
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                localizations.translate('welcome'),
                style: TextStyle(
                  fontSize: 18,
                  color:
                      uiProvider.isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Loading indicator
            if (!_isInitialized)
              const CircularProgressIndicator()
            else
              FadeTransition(
                opacity: _fadeAnimation,
                child: Icon(
                  Icons.check_circle,
                  size: 50,
                  color: Colors.green,
                ),
              ),

            const SizedBox(height: 20),

            // Status text
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                _isInitialized
                    ? localizations.translate('loading')
                    : 'Initializing...',
                style: TextStyle(
                  fontSize: 16,
                  color:
                      uiProvider.isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
