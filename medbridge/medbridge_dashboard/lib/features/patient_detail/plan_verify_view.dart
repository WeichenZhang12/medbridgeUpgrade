import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

import '../../core/providers.dart';
import '../../data/dashboard_data.dart';
import '../shell/dashboard_shell.dart';
import 'edit_item_dialog.dart';

/// Source lines ↔ extracted items, side by side on wide windows and
/// stacked on narrow ones. Pharmacists can edit each item.
class PlanVerifyView extends ConsumerWidget {
  const PlanVerifyView({required this.summary, super.key});
  final PcpSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final view = summary.plan;
    if (view == null) return Center(child: Text(l.dashNoPlan));
    final allergies = [
      for (final a in jsonDecode(view.plan.allergiesJson) as List) '$a',
    ];
    final unreadable = [
      for (final u in jsonDecode(view.plan.unrecognizedJson) as List) '$u',
    ];
    final pharmacist = ref.watch(isPharmacistProvider);
    final declines = {for (final x in summary.declines) x.planItemId: x};
    return ListView(
      padding: EdgeInsetsDirectional.all(d.gapM),
      children: [
        Text(
          allergies.isEmpty
              ? l.dashNoAllergies
              : l.dashAllergies(allergies.join(', ')),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (!pharmacist) ...[
          SizedBox(height: d.gapS),
          Text(l.dashOnlyPharmacist),
        ],
        SizedBox(height: d.gapM),
        const _ColumnHeadings(),
        for (final item in view.items)
          _ItemRow(
            item: item,
            patientId: summary.patient.id!,
            editable: pharmacist,
            decline: declines[item.id],
          ),
        if (unreadable.isNotEmpty) ...[
          SizedBox(height: d.gapL),
          Text(
            l.linesWeCouldntRead,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final line in unreadable) SourceQuote(text: line),
        ],
      ],
    );
  }
}

class _ColumnHeadings extends StatelessWidget {
  const _ColumnHeadings();

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    final style = Theme.of(context).textTheme.titleSmall;
    if (MediaQuery.sizeOf(context).width < compactWidthBreakpoint) {
      return const SizedBox.shrink();
    }
    return Row(
      children: [
        Expanded(child: Text(l.dashSourceLines, style: style)),
        Expanded(child: Text(l.dashExtracted, style: style)),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.patientId,
    required this.editable,
    this.decline,
  });
  final PlanItemRow item;
  final int patientId;
  final bool editable;
  final MedDecline? decline;

  @override
  Widget build(BuildContext context) {
    final d = MedDims.of(context);
    final source = SourceQuote(text: item.src);
    final card = _ItemCard(
      item: item,
      patientId: patientId,
      editable: editable,
      decline: decline,
    );
    final wide = MediaQuery.sizeOf(context).width >= compactWidthBreakpoint;
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: d.gapM),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: source),
                SizedBox(width: d.gapM),
                Expanded(child: card),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [source, card],
            ),
    );
  }
}

/// Plan action → its patient-facing chip label.
String actionLabel(String action, MedL10n l) => switch (action) {
  'start' => l.chipNew,
  'change' => l.chipChanged,
  'stop' => l.chipStopped,
  'hold' => l.chipPaused,
  _ => l.chipKeep,
};

class _ItemCard extends ConsumerWidget {
  const _ItemCard({
    required this.item,
    required this.patientId,
    required this.editable,
    this.decline,
  });
  final PlanItemRow item;
  final int patientId;
  final bool editable;

  /// The patient's standing "I don't plan to take this" (F12), if any.
  final MedDecline? decline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final c = MedColors.of(context);
    final lowConf = item.conf < 0.9;
    final details = [
      if (item.strength.isNotEmpty) item.strength,
      if (item.sigRaw.isNotEmpty) item.sigRaw,
      if (item.holdNote != null) '${l.dashHoldNote}: ${item.holdNote}',
    ].join(' · ');
    final declined = decline == null
        ? null
        : l.dashDeclined(
            [
              declineReasonLabel(decline!.reason, l),
              if (decline!.note != null) '"${decline!.note}"',
            ].join(' — '),
          );
    return Card(
      shape: lowConf
          ? RoundedRectangleBorder(
              side: BorderSide(
                color: c.amber,
                width: MedDims.of(context).strongBorderWidth,
              ),
              borderRadius: BorderRadius.circular(MedDims.of(context).radius),
            )
          : null,
      child: ListTile(
        visualDensity: densityFor(ref.watch(compactRowsProvider)),
        title: Text('${actionLabel(item.action, l)} — ${item.name}'),
        subtitle: Text(
          [
            details,
            if (lowConf) l.dashLowConfidence,
            ?declined,
          ].join('\n'),
        ),
        leading: decline == null
            ? null
            : Icon(Icons.do_not_disturb_on_outlined, color: c.amber),
        trailing: editable
            ? IconButton(
                tooltip: l.dashEditItem,
                icon: const Icon(Icons.edit),
                onPressed: () => showEditItemDialog(
                  context,
                  item: item,
                  patientId: patientId,
                ),
              )
            : null,
      ),
    );
  }
}

/// A stored F12 reason → its label (same wording the patient chose from).
String declineReasonLabel(String reason, MedL10n l) => switch (reason) {
  'side_effects' => l.declineReasonSideEffects,
  'cost' => l.declineReasonCost,
  'not_needed' => l.declineReasonNotNeeded,
  _ => l.declineReasonOther,
};
