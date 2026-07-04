import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/discover/presentation/screens/discover_screen.dart';
import '../features/social_feed/presentation/screens/home_feed_screen.dart';
import '../features/business/presentation/screens/business_directory_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/settings/presentation/screens/privacy_settings_screen.dart';
import '../features/memories/presentation/screens/memory_detail_screen.dart';
import '../features/memories/presentation/screens/create_memory_screen.dart';
import '../features/events/presentation/screens/event_detail_screen.dart';
import '../features/events/presentation/screens/create_event_screen.dart';
import '../features/business/presentation/screens/business_detail_screen.dart';
import '../features/business/presentation/screens/business_dashboard_screen.dart';
import 'app_shell.dart';

part 'router.g.dart';

@riverpod
NavigatorObserver? analyticsObserver(AnalyticsObserverRef ref) {
  try {
    return FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance);
  } catch (_) {
    return null;
  }
}

@riverpod
GoRouter router(RouterRef ref) {
  ref.watch(authNotifierProvider);

  final observer = ref.watch(analyticsObserverProvider);

  return GoRouter(
    initialLocation: '/app/discover',
    observers: [
      if (observer != null) observer,
    ],
    redirect: (context, state) {
      final authStateValue = ref.read(authNotifierProvider);
      
      if (authStateValue.isLoading || authStateValue.hasError) {
        return null;
      }
      
      final user = authStateValue.value;
      final isLoggedIn = user != null;
      
      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';
      
      if (!isLoggedIn) {
        final isAllowedRoute = isAuthRoute ||
            state.matchedLocation == '/app/discover' ||
            state.matchedLocation == '/app/feed' ||
            state.matchedLocation == '/app/business' ||
            state.matchedLocation == '/app/profile';
        if (isAllowedRoute) return null;
        return '/app/discover';
      }
      
      final isProfileIncomplete = user.username.isEmpty;
      if (isProfileIncomplete) {
        if (state.matchedLocation == '/onboarding') return null;
        return '/onboarding';
      }
      
      if (isAuthRoute || state.matchedLocation == '/' || state.matchedLocation == '/onboarding') {
        return '/app/discover';
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/discover',
                builder: (context, state) => const DiscoverScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/home',
                builder: (context, state) => const HomeFeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/business',
                builder: (context, state) => const BusinessDirectoryScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/profile/:id',
        builder: (context, state) => ProfileScreen(userId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'privacy',
            builder: (context, state) => const PrivacySettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/event/:id',
        builder: (context, state) => EventDetailScreen(eventId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/create-event',
        builder: (context, state) {
          final latVal = state.uri.queryParameters['lat'];
          final lngVal = state.uri.queryParameters['lng'];
          final lat = latVal != null ? double.tryParse(latVal) : null;
          final lng = lngVal != null ? double.tryParse(lngVal) : null;
          return CreateEventScreen(preSelectedLat: lat, preSelectedLng: lng);
        },
      ),
      GoRoute(
        path: '/memory/:id',
        builder: (context, state) => MemoryDetailScreen(memoryId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/create-memory',
        builder: (context, state) {
          final latVal = state.uri.queryParameters['lat'];
          final lngVal = state.uri.queryParameters['lng'];
          final lat = latVal != null ? double.tryParse(latVal) : null;
          final lng = lngVal != null ? double.tryParse(lngVal) : null;
          return CreateMemoryScreen(preSelectedLat: lat, preSelectedLng: lng);
        },
      ),
      GoRoute(
        path: '/business/:id',
        builder: (context, state) => BusinessDetailScreen(businessId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/business-dashboard',
        builder: (context, state) => const BusinessDashboardScreen(),
      ),
    ],
  );
}
