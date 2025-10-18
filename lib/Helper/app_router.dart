import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Fragments/main_fragment.dart';
import 'package:lsc/Helper/NavigationService.dart';
import 'package:lsc/on_boarding/on_boarding_screen.dart';
import 'package:lsc/Pages/AvailablePackages/available_packages.dart';
import 'package:lsc/Pages/Contact/contact_us.dart';
import 'package:lsc/Pages/Contract/contract.dart';
import 'package:lsc/Pages/Dashboard/dashboard.dart';
import 'package:lsc/Pages/Dashboard/services_screen.dart';
import 'package:lsc/Pages/Documents/documents.dart';
import 'package:lsc/Pages/ElectronicDocs/electronic_docs.dart';
import 'package:lsc/Pages/Meetings/meetings_page.dart';
import 'package:lsc/Pages/Notifications/notification_center.dart';
import 'package:lsc/Pages/PowerOfAttorney/power_of_attorney.dart';
import 'package:lsc/Pages/PreviousInvoices/previous_invoices.dart';
import 'package:lsc/Pages/Profile/more_page.dart';
import 'package:lsc/Pages/Profile/profile.dart';
import 'package:lsc/Pages/Reports/reports.dart';
import 'package:lsc/Pages/SearchServices/search_services.dart';
import 'package:lsc/Pages/shorieh_bot_page.dart';
import 'package:lsc/Pages/Terms/dynamic_terms.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/on_boarding/language_selection_screen.dart';
import 'package:lsc/on_boarding/splash_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:lsc/Providers/ui_provider.dart';

/// Global router configuration for the app
/// Supports deep linking and URL-based navigation for web
class AppRouter {
  static final AdvancedDrawerController _drawerController = AdvancedDrawerController();

  static GoRouter createRouter(BuildContext context) {
    final userProvider = Provider.of<PermissionsProvider>(context, listen: false);
    final uiProvider = Provider.of<UiProvider>(context, listen: false);

    return GoRouter(
      navigatorKey: NavigationService.navigatorKey,
      initialLocation: '/',
      debugLogDiagnostics: true,
      
      // Redirect logic for authentication and language selection
      redirect: (BuildContext context, GoRouterState state) {
        final userProvider = Provider.of<PermissionsProvider>(context, listen: false);
        final uiProvider = Provider.of<UiProvider>(context, listen: false);
        final isLoggedIn = userProvider.currentUser != null;
        final isLangSet = uiProvider.isLangSet;
        final hasSeenOnboarding = uiProvider.hasSeenOnboarding;
        
        final isGoingToSplash = state.matchedLocation == '/';
        final isGoingToLanguage = state.matchedLocation == '/language';
        final isGoingToOnboarding = state.matchedLocation == '/onboarding';
        final isGoingToLogin = state.matchedLocation == '/login';

        // If language not set, redirect to language selection
        if (!isLangSet && !isGoingToLanguage && !isGoingToSplash) {
          return '/language';
        }

        // If language is set but haven't seen onboarding, redirect to onboarding
        if (isLangSet && !hasSeenOnboarding && !isGoingToOnboarding && !isGoingToSplash && !isGoingToLanguage) {
          return '/onboarding';
        }

        // If not logged in and trying to access protected routes
        if (!isLoggedIn && !isGoingToLogin && !isGoingToOnboarding && !isGoingToLanguage && !isGoingToSplash) {
          return '/login';
        }

        // If logged in and trying to access login, language, or onboarding, redirect to home
        if (isLoggedIn && isLangSet && hasSeenOnboarding && (isGoingToLogin || isGoingToLanguage || isGoingToOnboarding)) {
          return '/home';
        }

        return null; // No redirect needed
      },

      routes: [
        // Splash Screen
        GoRoute(
          path: '/',
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),

        // Language Selection
        GoRoute(
          path: '/language',
          name: 'language',
          builder: (context, state) => const LanguageScreen(),
        ),

        // Onboarding
        GoRoute(
          path: '/onboarding',
          name: 'onboarding',
          builder: (context, state) => const OnBoardingScreen(),
        ),

        // Login
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginForm(),
        ),

        // Main Fragment (Home/Dashboard)
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) {
            final indexToStart = state.uri.queryParameters['index'];
            return MainFragment(
              indexToStart: indexToStart != null ? int.parse(indexToStart) : 0,
            );
          },
        ),

        // Dashboard
        GoRoute(
          path: '/dashboard',
          name: 'dashboard',
          builder: (context, state) => Dashboard(controller: _drawerController),
        ),

        // Services
        GoRoute(
          path: '/services',
          name: 'services',
          builder: (context, state) => ServicesScreen(),
        ),

        // Meetings
        GoRoute(
          path: '/meetings',
          name: 'meetings',
          builder: (context, state) => MeetingsPage(controller: _drawerController),
        ),

        // Profile
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => ProfileScreen(),
        ),

        // Shorieh Bot
        GoRoute(
          path: '/bot',
          name: 'bot',
          builder: (context, state) => ShoriehBotPage(controller: _drawerController),
        ),

        // Previous Invoices
        GoRoute(
          path: '/invoices',
          name: 'invoices',
          builder: (context, state) => PreviousInvoices(controller: _drawerController),
        ),

        // Documents
        GoRoute(
          path: '/documents',
          name: 'documents',
          builder: (context, state) => Documents(controller: _drawerController),
        ),

        // Electronic Documents
        GoRoute(
          path: '/electronic-docs',
          name: 'electronic-docs',
          builder: (context, state) => ElectronicDocsPage(controller: _drawerController),
        ),

        // Power of Attorney
        GoRoute(
          path: '/power-of-attorney',
          name: 'power-of-attorney',
          builder: (context, state) => PowerOfAttorney(controller: _drawerController),
        ),

        // Available Packages
        GoRoute(
          path: '/packages',
          name: 'packages',
          builder: (context, state) => AvailablePackages(controller: _drawerController),
        ),

        // Reports
        GoRoute(
          path: '/reports',
          name: 'reports',
          builder: (context, state) => Reports(controller: _drawerController),
        ),

        // Notifications
        GoRoute(
          path: '/notifications',
          name: 'notifications',
          builder: (context, state) => const NotificationCenter(),
        ),

        // Contract
        GoRoute(
          path: '/contract',
          name: 'contract',
          builder: (context, state) => MyContractPage(controller: _drawerController),
        ),

        // More Page
        GoRoute(
          path: '/more',
          name: 'more',
          builder: (context, state) => ProfileScreen(),
        ),

        // Contact Us
        GoRoute(
          path: '/contact',
          name: 'contact',
          builder: (context, state) => ContactUsPage(controller: _drawerController),
        ),

        // Terms and Conditions
        GoRoute(
          path: '/terms',
          name: 'terms',
          builder: (context, state) {
            final termName = state.uri.queryParameters['termName'] ?? 'terms_and_conditions';
            final titleKey = state.uri.queryParameters['titleKey'] ?? 'terms_and_conditions';
            return DynamicTermsPage(
              termName: termName,
              titleKey: titleKey,
              controller: _drawerController,
            );
          },
        ),

        // Search Services
        GoRoute(
          path: '/search',
          name: 'search',
          builder: (context, state) => SearchServices(controller: _drawerController),
        ),
      ],

      // Error page
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Page not found: ${state.matchedLocation}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Go to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Navigate to a named route
  static void navigateTo(BuildContext context, String routeName, {Map<String, dynamic>? queryParams}) {
    if (queryParams != null && queryParams.isNotEmpty) {
      final uri = Uri(path: routeName, queryParameters: queryParams.map((key, value) => MapEntry(key, value.toString())));
      context.go(uri.toString());
    } else {
      context.go(routeName);
    }
  }

  /// Navigate to a route by name
  static void navigateToNamed(BuildContext context, String name, {Map<String, dynamic>? queryParams}) {
    if (queryParams != null && queryParams.isNotEmpty) {
      context.goNamed(name, queryParameters: queryParams);
    } else {
      context.goNamed(name);
    }
  }

  /// Go back
  static void goBack(BuildContext context) {
    context.pop();
  }
}
