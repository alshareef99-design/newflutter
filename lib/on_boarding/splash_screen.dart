import 'package:flutter/material.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Fragments/main_fragment.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Services/shorebird_update_service.dart';
import 'package:lsc/on_boarding/language_selection_screen.dart';
import 'package:provider/provider.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoAnimationController;
  late Animation<double> _logoAnimation;
  late AnimationController _fadeAnimationController;
  late Animation<double> _fadeAnimation;

  bool _isInitialized = false;
  bool _isUpdateChecked = false;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _logoAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _logoAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoAnimationController,
      curve: Curves.elasticOut,
    ));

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
    _logoAnimationController.forward();

    // Start initialization process
    _initializeApp();
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _fadeAnimationController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    try {
      // Simulate some initialization time
      await Future.delayed(const Duration(milliseconds: 1500));

      // Start fade animation
      _fadeAnimationController.forward();

      // Check for updates
      await _checkForUpdates();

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

  Future<void> _checkForUpdates() async {
    if (_isUpdateChecked) return;

    final updateService = ShorebirdUpdateService();
    updateService.initialize();

    // Check if Shorebird is available
    if (!updateService.isUpdaterAvailable) {
      debugPrint(
          'Shorebird is not available. Please make sure the app was generated via `shorebird release` and that it is running in release mode.');
      return;
    }

    try {
      final status = await updateService.checkForUpdate();
      debugPrint('Update status: $status');

      if (!mounted) return;

      switch (status) {
        case UpdateStatus.upToDate:
          debugPrint('No update available');
          break;
        case UpdateStatus.outdated:
          debugPrint('Update available, showing dialog');
          await _showUpdateAvailableDialog(updateService);
          break;
        case UpdateStatus.restartRequired:
          debugPrint('Update downloaded, showing restart dialog');
          await _showRestartRequiredDialog(updateService);
          break;
        case UpdateStatus.unavailable:
          debugPrint('Update unavailable');
          break;
      }

      _isUpdateChecked = true;
    } catch (e) {
      debugPrint('Error checking for updates: $e');
      _isUpdateChecked = true;
    }
  }

  Future<void> _showUpdateAvailableDialog(
      ShorebirdUpdateService updateService) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => UpdateDialog(
        onUpdatePressed: () async {
          Navigator.of(context).pop(); // Close update dialog

          // Show updating dialog
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const UpdatingDialog(),
          );

          try {
            await updateService.downloadUpdate();

            // Close updating dialog
            Navigator.of(context).pop();

            // Show restart dialog
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => RestartDialog(
                onRestartPressed: () async {
                  await updateService.restartApp();
                },
              ),
            );
          } catch (e) {
            // Close updating dialog
            Navigator.of(context).pop();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to download update. Please try again.'),
              ),
            );
          }
        },
        onLaterPressed: () {
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Future<void> _showRestartRequiredDialog(
      ShorebirdUpdateService updateService) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => RestartDialog(
        onRestartPressed: () async {
          await updateService.restartApp();
        },
      ),
    );
  }

  Future<void> _navigateToNextScreen() async {
    if (!mounted) return;

    final uiProvider = Provider.of<UiProvider>(context, listen: false);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: false);

    bool isLoggedIn = userProvider.currentUser != null;

    if (!uiProvider.isLangSet) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LanguageScreen(),
        ),
      );
    } else if (isLoggedIn) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => MainFragment(
            indexToStart: userProvider.isSubscribed ? 0 : 0,
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LoginForm(),
        ),
      );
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
            // Logo Animation
            AnimatedBuilder(
              animation: _logoAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _logoAnimation.value,
                  child: Container(
                    width: 150,
                    height: 150,
                    child: Hero(
                        tag: 'logo_mini',
                        child: Image.asset('assets/Images/logo_mini.png')),
                  ),
                );
              },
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
