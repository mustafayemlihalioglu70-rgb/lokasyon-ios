import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'core/services/logger_service.dart';
import 'core/services/isar_service.dart';
import 'core/utils/firestore_seeder.dart';
import 'app/router.dart';
import 'core/services/connectivity_observer.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/premium_splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Setup custom global error widget builder
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Bir Hata Oluştu',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Beklenmedik bir sorunla karşılaştık. Lütfen uygulamayı kapatıp tekrar açmayı deneyin.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      details.exceptionAsString(),
                      style: const TextStyle(color: Colors.red, fontSize: 11, fontFamily: 'monospace'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  };

  try {
    // Initialize Firebase Core. Options will be loaded from platform config files.
    await Firebase.initializeApp();
    LoggerService.i('Firebase initialized successfully.');

    // Seed database if empty
    try {
      await FirestoreSeeder.seedIfEmpty();
      LoggerService.i('Firestore check/seeding finished.');
    } catch (e, stack) {
      LoggerService.e('Failed to seed firestore database', e, stack);
    }

    // Initialize App Check with debug token for phone verification testing
    if (kDebugMode) {
      // ignore: deprecated_member_use
      await FirebaseAppCheck.instance.activate(
        // ignore: deprecated_member_use
        androidProvider: AndroidProvider.debug,
        // ignore: deprecated_member_use
        appleProvider: AppleProvider.debug,
      );
    } else {
      // ignore: deprecated_member_use
      await FirebaseAppCheck.instance.activate(
        // ignore: deprecated_member_use
        androidProvider: AndroidProvider.playIntegrity,
        // ignore: deprecated_member_use
        appleProvider: AppleProvider.deviceCheck,
      );
    }
    LoggerService.i('Firebase App Check activated successfully.');


    // Initialize Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
    LoggerService.i('Firebase Crashlytics error hooks configured.');
    
    // Clear database to clean old mock posts/images and start fresh

    await FirestoreSeeder.seedIfEmpty();
    LoggerService.i('Firestore seed checked.');
  } catch (e, stack) {
    LoggerService.e('Firebase initialization failed. Make sure options are configured.', e, stack);
  }

  try {
    // Initialize Isar cache database
    await IsarService.init();
  } catch (e, stack) {
    LoggerService.e('Isar initialization failed.', e, stack);
  }

  runApp(
    const ProviderScope(
      child: LokasyonApp(),
    ),
  );
}

class LokasyonApp extends ConsumerWidget {
  const LokasyonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Start watching connectivity observer
    ref.watch(connectivityObserverProvider);

    final goRouter = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Lokasyon',
      theme: AppTheme.themeData,
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return PremiumSplashScreen(
          child: child ?? const SizedBox(),
        );
      },
    );
  }
}
