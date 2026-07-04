import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/social_feed/presentation/providers/social_feed_providers.dart';
import '../services/logger_service.dart';

part 'connectivity_observer.g.dart';

@riverpod
void connectivityObserver(ConnectivityObserverRef ref) {
  LoggerService.d('ConnectivityObserver initialized.');
  
  final subscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
    LoggerService.d('Connectivity changed: $results');
    if (results.isNotEmpty && !results.contains(ConnectivityResult.none)) {
      LoggerService.i('Device is online. Triggering offline queue sync...');
      ref.read(feedRepositoryProvider).syncOfflineQueue();
    }
  });

  ref.onDispose(() {
    LoggerService.d('ConnectivityObserver disposed.');
    subscription.cancel();
  });
}
