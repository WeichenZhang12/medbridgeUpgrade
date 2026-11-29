import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'app.dart';
import 'core/providers.dart';
import 'data/dashboard_repository.dart';

/// Composition root: error net first, then the real client injected once.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = FlutterError.presentError;
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught: $error\n$stack');
    return true;
  };

  final client = Client(await getServerUrl())
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();
  await client.auth.initialize();

  runApp(
    ProviderScope(
      // No silent automatic retries: a failed load shows its error and a
      // "Try again" button instead of an endless loading state.
      retry: (_, _) => null,
      overrides: [
        clientProvider.overrideWithValue(client),
        repositoryProvider.overrideWithValue(ServerDashboardRepository(client)),
      ],
      child: const DashboardApp(),
    ),
  );
}
