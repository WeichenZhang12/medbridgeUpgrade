import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_demo_server/med_demo_server.dart';
import 'package:med_ui/med_ui.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../core/browser_demo.dart';
import '../../core/providers.dart';

/// Email one-time code sign-in for care-team accounts.
class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final idle = ref.watch(idleSignOutProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.dashTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: d.maxContentWidth),
          child: ListView(
            padding: EdgeInsetsDirectional.all(d.gapM),
            children: [
              if (idle) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l.sessionExpired,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                SizedBox(height: d.gapM),
              ],
              Text(
                l.dashAuditNote,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: d.gapL),
              if (kBrowserDemo) ...[
                DemoSignInNotice(
                  code: demoSignInCode,
                  groups: [
                    (
                      heading: l.demoCareTeam,
                      emails: const [
                        'pharmacist@medbridge.test',
                        'clinician@medbridge.test',
                        'pcp@medbridge.test',
                      ],
                    ),
                  ],
                  onReset: () => _resetDemo(context, ref),
                ),
                SizedBox(height: d.gapL),
              ],
              SignInWidget(
                client: ref.watch(clientProvider),
                onAuthenticated: () {
                  ref.read(idleSignOutProvider.notifier).clear();
                  context.go('/patients');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _resetDemo(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = MedL10n.of(context).demoResetDone;
    await ref.read(demoServerProvider)?.reset();
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(done)));
  }
}
