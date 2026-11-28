// The framework delegates are deprecated in favour of material_ui's, but
// Serverpod's sign-in widgets still read the framework Material types.
// ignore_for_file: deprecated_member_use
import 'package:flutter_localizations/flutter_localizations.dart' as legacy;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';

import 'core/idle_timeout.dart';
import 'routing/router.dart';

/// The dashboard: light theme, EN, routing from [routerProvider].
class DashboardApp extends ConsumerWidget {
  const DashboardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'MedBridge — care teams',
      debugShowCheckedModeBanner: false,
      theme: buildMedTheme(MedThemeVariant.values.first),
      themeAnimationStyle: AnimationStyle.noAnimation,
      locale: const Locale('en'),
      supportedLocales: MedL10n.supportedLocales,
      localizationsDelegates: const [
        ...medLocalizationsDelegates,
        legacy.GlobalMaterialLocalizations.delegate,
        legacy.GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) =>
          IdleTimeout(child: child ?? const SizedBox()),
    );
  }
}
