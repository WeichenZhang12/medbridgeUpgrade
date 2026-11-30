import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';

import '../../core/providers.dart';
import '../../data/dashboard_data.dart';
import '../../data/dashboard_repository.dart';
import '../common/async_body.dart';

/// Material 3 compact breakpoint: below it the rail becomes a bottom bar.
const compactWidthBreakpoint = 600.0;

/// The signed-in frame: NavigationRail on wide windows, NavigationBar on
/// narrow ones, chosen once here by width (never by platform).
class DashboardShell extends ConsumerWidget {
  const DashboardShell({required this.shell, super.key});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider);
    // Loading and error states get a page of their own (title + sign-out),
    // so a failure is never an empty screen.
    return me.when(
      skipLoadingOnRefresh: true,
      data: (view) => view.roles.any(clinicianRoles.contains)
          ? _Frame(shell: shell)
          : const _NotClinician(),
      loading: () => const _Page(child: DelayedSkeleton()),
      error: (e, _) => _Page(
        child: LoadError(error: e, onRetry: () => ref.invalidate(meProvider)),
      ),
    );
  }
}

class _Frame extends ConsumerWidget {
  const _Frame({required this.shell});
  final StatefulNavigationShell shell;

  void _go(int i) =>
      shell.goBranch(i, initialLocation: i == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final compact = MediaQuery.sizeOf(context).width < compactWidthBreakpoint;
    final destinations = [
      (Icons.people, l.dashPatients),
      (Icons.flag, l.dashFlags),
      (Icons.question_answer, l.dashInbox),
    ];
    return Scaffold(
      appBar: AppBar(
        // Phones: the short name, so the title is not cut off.
        title: Text(compact ? l.appName : l.dashTitle),
        actions: const [_DensityToggle(), _SignOutButton()],
      ),
      bottomNavigationBar: compact
          ? NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _go,
              destinations: [
                for (final (icon, label) in destinations)
                  NavigationDestination(icon: Icon(icon), label: label),
              ],
            )
          : null,
      body: compact
          ? shell
          : Row(
              children: [
                NavigationRail(
                  selectedIndex: shell.currentIndex,
                  onDestinationSelected: _go,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final (icon, label) in destinations)
                      NavigationRailDestination(
                        icon: Icon(icon),
                        label: Text(label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: shell),
              ],
            ),
    );
  }
}

class _DensityToggle extends ConsumerWidget {
  const _DensityToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compact = ref.watch(compactRowsProvider);
    return IconButton(
      tooltip: MedL10n.of(context).density,
      isSelected: compact,
      icon: const Icon(Icons.density_medium),
      selectedIcon: const Icon(Icons.density_small),
      onPressed: () => ref.read(compactRowsProvider.notifier).toggle(),
    );
  }
}

class _SignOutButton extends ConsumerWidget {
  const _SignOutButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: MedL10n.of(context).signOut,
      icon: const Icon(Icons.logout),
      onPressed: () => ref.read(repositoryProvider).signOut(),
    );
  }
}

/// A bare page with the title and sign-out, for whole-screen states.
class _Page extends StatelessWidget {
  const _Page({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(MedL10n.of(context).dashTitle),
      actions: const [_SignOutButton()],
    ),
    body: child,
  );
}

class _NotClinician extends ConsumerWidget {
  const _NotClinician();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.dashTitle),
        actions: const [_SignOutButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: d.maxContentWidth),
          child: Padding(
            padding: EdgeInsetsDirectional.all(d.gapL),
            child: Text(
              l.dashNotClinician,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      ),
    );
  }
}
