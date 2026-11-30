import 'package:med_demo_server/src/demo_server.dart';
import 'package:medbridge_client/medbridge_client.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    show ClientAuthSessionManager;

/// A [Client] whose calls never leave the browser: every endpoint call is
/// answered by [server]. Streaming calls are not used by the apps.
class DemoClient extends Client {
  /// Creates a client over [server]. The host is never contacted.
  DemoClient(this.server) : super('http://browser-demo.invalid/');

  /// The in-browser server.
  final DemoServer server;

  @override
  Future<T> callServerEndpoint<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    bool authenticated = true,
  }) async {
    final keys = authKeyProvider;
    final caller = authenticated && keys is ClientAuthSessionManager
        ? keys.authInfo?.authUserId
        : null;
    final result = await server.handle(endpoint, method, args, caller: caller);
    return result as T;
  }
}
