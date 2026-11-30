/// In-browser stand-in for the MedBridge server, for the GitHub Pages
/// "browser demo" build only. Synthetic data; nothing leaves the browser.
library;

export 'src/demo_client.dart';
export 'src/demo_db.dart' show DemoDb, DemoUser;
export 'src/demo_seed.dart' show seedAccounts, seedInvites;
export 'src/demo_server.dart' show DemoServer, DemoStorage, demoSignInCode;
