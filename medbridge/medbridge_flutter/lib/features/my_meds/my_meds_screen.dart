import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_core/med_core.dart' as core;
import 'package:med_ui/med_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

import '../../core/app_settings.dart';
import '../../data/adapters.dart';
import '../../data/app_data.dart';
import '../decline/decline_sheet.dart';
import '../home/state_views.dart';
import 'med_groups.dart';

/// My meds (A13.4): "4 of 6 bottles checked", status chip + scanned state,
/// plain-language directions, the pick-up checklist (F4), and results for
/// bottles not on the plan. Medicines are grouped by what they are often used
/// for (F13); red items stay first, in their own list.
class MyMedsScreen extends ConsumerWidget {
  const MyMedsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final plan = ref.watch(planProvider);
    final history = ref.watch(historyProvider).value ?? const <ScanHistoryEntry>[];
    final lang = ref.watch(settingsProvider).lang ?? core.Lang.en;
    final declines = ref.watch(declinesProvider).value ?? const <int, MedDecline>{};
    final isCaregiver = ref.watch(activePatientProvider)?.isCaregiver ?? false;
    final ingredientClasses = ref.watch(ingredientClassesProvider);
    return plan.when(
      loading: () => const DelayedSkeleton(),
      error: (e, _) => ErrorView(error: e, onRetry: () => refreshAll(ref)),
      data: (p) {
        if (p == null) return Center(child: Text(l.emptyToday, textAlign: TextAlign.center));
        final latestByItem = <String, ScanHistoryEntry>{};
        for (final e in history.reversed) {
          if (e.recon.itemKey != null) latestByItem[e.recon.itemKey!] = e;
        }
        final offPlan = history.where((e) => e.recon.itemKey == null || e.recon.reason.startsWith('SAME_CLASS_AS')).toList();
        final checked = p.items.where((i) => latestByItem.containsKey(i.itemKey)).length;
        final pickUp = p.items.where((i) => (i.action == 'start' || i.action == 'change') && !latestByItem.containsKey(i.itemKey)).toList();
        // Red results sort first (A13.2 #2), then the rest by group (F13).
        final layout = groupPlanItems(
          p.items,
          isRed: (r) => latestByItem[r.itemKey]?.recon.sev == 'red',
          groupOf: (r) => groupOfItem(r, ingredientClasses),
        );
        Widget card(PlanItemRow item) => Padding(
          padding: EdgeInsetsDirectional.only(bottom: d.gapS),
          child: _MedCard(
            item: item,
            entry: latestByItem[item.itemKey],
            lang: lang,
            decline: declines[item.id],
            canDecline: !isCaregiver,
          ),
        );
        return ListView(
          padding: EdgeInsetsDirectional.all(d.gapM),
          children: [
            Row(children: [
              Icon(p.plan.status == PlanStatus.verified ? Icons.verified : Icons.pending, color: MedColors.of(context).brand),
              SizedBox(width: d.gapS),
              Expanded(child: Text(p.plan.status == PlanStatus.verified ? l.verified : l.unverified)),
            ]),
            SizedBox(height: d.gapS),
            Text(l.bottlesChecked(checked, p.items.length), style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: d.gapM),
            if (layout.attention.isNotEmpty) ...[
              SectionHeader(
                icon: core.Severity.red.icon,
                color: MedColors.of(context).red,
                text: l.needsAttention(layout.attention.length),
              ),
              for (final item in layout.attention) card(item),
              SizedBox(height: d.gapS),
            ],
            Text(l.groupNote, style: Theme.of(context).textTheme.bodySmall),
            SizedBox(height: d.gapS),
            for (final (group, list) in layout.groups) ...[
              SectionHeader(icon: group.icon, text: group.label(l)),
              for (final item in list) card(item),
              SizedBox(height: d.gapS),
            ],
            if (pickUp.isNotEmpty) ...[
              SizedBox(height: d.gapM),
              Text(l.pickUpFromPharmacy, style: Theme.of(context).textTheme.titleLarge),
              for (final i in pickUp) ListTile(leading: const Icon(Icons.local_pharmacy), title: Text(i.name)),
            ],
            if (offPlan.isNotEmpty) ...[
              SizedBox(height: d.gapM),
              for (final e in offPlan)
                Card(
                  child: ListTile(
                    title: Text(e.scan.name),
                    subtitle: Padding(
                      padding: EdgeInsetsDirectional.only(top: d.gapXs),
                      child: Align(alignment: AlignmentDirectional.centerStart, child: SeverityBadge(sev: sevOf(e.recon.sev), status: statusOf(e.recon.status))),
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _MedCard extends ConsumerWidget {
  const _MedCard({
    required this.item,
    required this.entry,
    required this.lang,
    required this.decline,
    required this.canDecline,
  });
  final PlanItemRow item;
  final ScanHistoryEntry? entry;
  final core.Lang lang;

  /// The patient's standing "I don't plan to take this" (F12), if any.
  final MedDecline? decline;

  /// Only the patient may decline or undo; caregivers see it read-only.
  final bool canDecline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final c = itemToCore(item);
    final sig = c.sig == null ? null : core.renderSig(c.sig!, lang, core.ShippedRules.templates);
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: EdgeInsetsDirectional.all(d.gapM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.name, style: t.titleMedium),
            if (item.sigRaw.isNotEmpty) Text(sig ?? l.askPharmacist),
            if (item.action == 'stop') Text(l.stopShort),
            if (item.action == 'hold') Text(l.msgPlanHold((item.holdNote ?? l.untilFollowUp).replaceFirst('until ', ''))),
            SizedBox(height: d.gapS),
            Wrap(spacing: d.gapS, runSpacing: d.gapS, crossAxisAlignment: WrapCrossAlignment.center, children: [
              if (entry != null) SeverityBadge(sev: sevOf(entry!.recon.sev), status: statusOf(entry!.recon.status)),
              Text(entry != null ? l.scanned : l.notScannedYet),
            ]),
            if (decline != null) ...[
              SizedBox(height: d.gapS),
              _DeclinedNotice(decline: decline!),
              if (canDecline)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    icon: const Icon(Icons.undo),
                    // The care team asked to keep taking it: agreeing undoes the decline.
                    label: Text(decline!.response == 'keep_taking' ? l.declineAcceptKeep : l.declineUndo),
                    onPressed: () => undoDecline(context, ref, decline!),
                  ),
                ),
            ] else if (canDecline && declinableActions.contains(item.action))
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.do_not_disturb_on_outlined),
                  label: Text(l.declineButton),
                  onPressed: () => showDeclineSheet(context, ref, item),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "You chose not to take this. Your care team was told." plus the reason.
class _DeclinedNotice extends StatelessWidget {
  const _DeclinedNotice({required this.decline});
  final MedDecline decline;

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final c = MedColors.of(context);
    // F12 care-team response, shown under the patient's own notice.
    final response = switch (decline.response) {
      'keep_taking' => l.declineCareTeamKeep(decline.responseNote ?? ''),
      'contacted' => [l.declineCareTeamSeen, ?decline.responseNote].join(' '),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.do_not_disturb_on_outlined, color: c.amber),
            SizedBox(width: d.gapS),
            Expanded(
              child: Text('${l.declinedNotice}\n${l.declinedReason(declineReasonLabel(decline.reason, l))}'),
            ),
          ],
        ),
        if (response != null) ...[
          SizedBox(height: d.gapS),
          Container(
            padding: EdgeInsetsDirectional.all(d.gapS),
            decoration: BoxDecoration(
              color: c.infoContainer,
              borderRadius: BorderRadius.circular(d.radius),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.forum_outlined, color: c.info),
                SizedBox(width: d.gapS),
                Expanded(child: Text(response)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
