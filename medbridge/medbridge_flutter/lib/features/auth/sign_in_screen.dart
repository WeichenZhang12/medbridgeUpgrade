import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_demo_server/med_demo_server.dart';
import 'package:med_ui/med_ui.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../core/browser_demo.dart';
import '../../core/providers.dart';
import '../../data/app_data.dart';

/// F1 sign-in. Email one-time code today; Google and phone OTP appear here
/// automatically once their server IdPs are configured (HUMAN, B0).
class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.appName)),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: d.maxContentWidth),
          child: ListView(
            padding: EdgeInsetsDirectional.all(d.gapM),
            children: [
              Text(l.tagline, style: Theme.of(context).textTheme.headlineSmall),
              SizedBox(height: d.gapL),
              if (kBrowserDemo) ...[
                DemoSignInNotice(
                  code: demoSignInCode,
                  groups: [
                    (
                      heading: l.demoPatients,
                      emails: const [
                        'rdoe@medbridge.test',
                        'jsmith@medbridge.test',
                      ],
                    ),
                    (
                      heading: l.demoCareTeam,
                      emails: const ['caregiver@medbridge.test'],
                    ),
                  ],
                  onReset: () => _resetDemo(context, ref),
                ),
                SizedBox(height: d.gapL),
              ],
              SignInWidget(
                client: ref.watch(clientProvider),
                onAuthenticated: () {
                  ref.invalidate(meProvider);
                  context.go('/');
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
