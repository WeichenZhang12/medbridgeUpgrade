import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

import '../../data/dashboard_data.dart';
import '../common/async_body.dart';
import '../shell/dashboard_shell.dart' show compactWidthBreakpoint;
import 'plan_verify_view.dart';
import 'summary_view.dart';

/// One patient: plan verification and the read-only summary.
/// Keys: J / K next / previous patient, V verify (pharmacist).
class PatientScreen extends ConsumerWidget {
  const PatientScreen({required this.patientId, super.key});
  final int patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(summaryProvider(patientId));
    return AsyncBody(
      value: summary,
      onRetry: () => ref.invalidate(summaryProvider(patientId)),
      builder: (s) => _PatientShortcuts(
        summary: s,
        child: DefaultTabController(
          length: 2,
          child: MediaQuery.sizeOf(context).width < compactWidthBreakpoint
              ? _CompactLayout(summary: s)
              : Column(
                  children: [
                    _Header(summary: s),
                    const _Tabs(),
                    Expanded(child: _TabViews(summary: s)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _TabViews extends StatelessWidget {
  const _TabViews({required this.summary});
  final PcpSummary summary;

  @override
  Widget build(BuildContext context) => TabBarView(
    children: [
      PlanVerifyView(summary: summary),
      SummaryView(summary: summary),
    ],
  );
}

/// Phones: the header scrolls away with the list and the tabs stay pinned,
/// so the plan gets the whole screen.
class _CompactLayout extends StatelessWidget {
  const _CompactLayout({required this.summary});
  final PcpSummary summary;

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, _) => [
        SliverToBoxAdapter(child: _Header(summary: summary, compact: true)),
        SliverPersistentHeader(pinned: true, delegate: _PinnedTabs(context)),
      ],
      body: _TabViews(summary: summary),
    );
  }
}

class _PinnedTabs extends SliverPersistentHeaderDelegate {
  _PinnedTabs(BuildContext context)
    : _height = MediaQuery.textScalerOf(context).scale(kTextTabBarHeight);
  final double _height;

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: const _Tabs(),
  );

  @override
  bool shouldRebuild(_PinnedTabs old) => old._height != _height;
}

class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    return TabBar(
      tabs: [
        Tab(text: l.dashVerify),
        Tab(text: l.dashSummary),
      ],
    );
  }
}

/// J / K move through the patient list in its red-first order; V verifies.
class _PatientShortcuts extends ConsumerWidget {
  const _PatientShortcuts({required this.summary, required this.child});
  final PcpSummary summary;
  final Widget child;

  void _step(BuildContext context, WidgetRef ref, int delta) {
    final ids = [
      for (final p
          in ref.read(patientsProvider).value ?? const <PatientSummary>[])
        p.patientId,
    ];
    final i = ids.indexOf(summary.patient.id!);
    if (i < 0 || ids.isEmpty) return;
    final next = ids[(i + delta) % ids.length];
    context.go('/patients/$next');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyJ): () =>
            _step(context, ref, 1),
        const SingleActivator(LogicalKeyboardKey.keyK): () =>
            _step(context, ref, -1),
        const SingleActivator(LogicalKeyboardKey.keyV): () =>
            verifyPlan(context, ref, summary),
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.summary, this.compact = false});
  final PcpSummary summary;

  /// Phones: a back arrow to the list, and no keyboard-shortcut hint.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final p = summary.patient;
    final plan = summary.plan?.plan;
    final verified = plan?.status == PlanStatus.verified;
    final canVerify =
        ref.watch(isPharmacistProvider) && plan != null && !verified;
    return Padding(
      padding: EdgeInsetsDirectional.all(d.gapM),
      child: Wrap(
        spacing: d.gapM,
        runSpacing: d.gapS,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (compact)
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const BackButtonIcon(),
              onPressed: () => context.go('/patients'),
            ),
          Text(p.firstName, style: Theme.of(context).textTheme.headlineSmall),
          if (p.birthYear != null) Text(l.dashBorn(p.birthYear!)),
          if (plan == null)
            Text(l.dashNoPlan)
          else
            Chip(
              avatar: Icon(verified ? Icons.verified : Icons.pending),
              label: Text(verified ? l.verified : l.unverified),
            ),
          if (canVerify)
            FilledButton.icon(
              onPressed: () => verifyPlan(context, ref, summary),
              icon: const Icon(Icons.verified),
              label: Text(l.verify),
            ),
          if (!compact)
            Text(l.dashShortcuts, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Verifies the plan (pharmacists only; the server re-checks the role).
Future<void> verifyPlan(
  BuildContext context,
  WidgetRef ref,
  PcpSummary s,
) async {
  final plan = s.plan?.plan;
  if (plan == null || plan.status == PlanStatus.verified) return;
  if (!ref.read(isPharmacistProvider)) return;
  final messenger = ScaffoldMessenger.of(context);
  final l = MedL10n.of(context);
  try {
    await ref.read(actionsProvider).verifyPlan(s.patient.id!, plan.id!);
    messenger.showSnackBar(SnackBar(content: Text(l.dashPlanVerified)));
  } on Exception catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(saveErrorText(e, l))));
  }
}

/// A write failure as plain text: the server's access message, or generic.
String saveErrorText(Object e, MedL10n l) =>
    e is AccessDeniedException ? e.message : l.dashSaveFailed;
