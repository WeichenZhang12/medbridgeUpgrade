import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:med_demo_server/med_demo_server.dart';
import 'package:medbridge_client/medbridge_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// True only in the GitHub Pages build
/// (`--dart-define=MEDBRIDGE_BROWSER_DEMO=true`). Then there is no server:
/// a [DemoServer] answers every call inside the browser, with synthetic data
/// saved in localStorage. Every other build talks to the real server.
const kBrowserDemo = bool.fromEnvironment('MEDBRIDGE_BROWSER_DEMO');

/// The in-browser server, or `null` in a normal build.
final demoServerProvider = Provider<DemoServer?>((ref) => null);

/// localStorage, shared by the patient app and the dashboard because both
/// are served from one origin.
class _PrefsDemoStorage implements DemoStorage {
  final _prefs = SharedPreferencesAsync();
  static const _key = 'medbridge.browserDemo.db';

  @override
  Future<String?> read() => _prefs.getString(_key);

  @override
  Future<void> write(String json) => _prefs.setString(_key, json);

  @override
  Future<void> clear() => _prefs.remove(_key);
}

/// Builds the browser-demo client. Each app keeps its own sign-in (as two
/// different servers' sites would), so the patient app and the dashboard
/// can be signed in as different people at once.
Future<(Client, DemoServer)> createBrowserDemoClient() async {
  final lexicon = await rootBundle.loadString(
    'packages/med_core/assets/lexicon.tsv',
  );
  final server = DemoServer(_PrefsDemoStorage(), lexiconTsv: lexicon);
  final client = DemoClient(server)
    ..authSessionManager = FlutterAuthSessionManager(
      storage: SecureClientAuthSuccessStorage(
        authSuccessStorageKey: 'medbridge.browserDemo.auth.dashboard',
      ),
    );
  return (client, server);
}
