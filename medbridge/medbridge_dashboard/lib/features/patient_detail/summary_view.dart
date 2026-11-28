import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

import '../common/actions_ui.dart';
import 'plan_verify_view.dart';

/// Read-only PCP summary: plan, scanned bottles (with review), questions
/// (with answer). The same view serves pharmacists, clinicians and PCPs.
class SummaryView extends StatelessWidget {
  const SummaryView({required this.summary, super.key});
  final PcpSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final heading = Theme.of(context).textTheme.titleMedium;
    final patientId = summary.patient.id!;
    final items = summary.plan?.items ?? const <PlanItemRow>[];
    return ListView(
      padding: EdgeInsetsDirectional.all(d.gapM),
      children: [
        Text(l.dashSourceLines, style: heading),
        if (items.isEmpty) Text(l.dashNoPlan),
        for (final i in items)
          ListTile(
            title: Text(
              '${actionLabel(i.action, l)} — ${i.name} ${i.strength}'.trim(),
            ),
            subtitle: i.sigRaw.isEmpty ? null : Text(i.sigRaw),
          ),
        SizedBox(height: d.gapL),
        Text(l.dashScans, style: heading),
        for (final e in summary.history)
          ScanResultTile(
            patientId: patientId,
            reconId: e.recon.id!,
            name: e.scan.name,
            status: e.recon.status,
            sev: e.recon.sev,
            reason: e.recon.reason,
            resolvedNote: e.recon.resolvedNote,
          ),
        SizedBox(height: d.gapL),
        Text(l.dashInbox, style: heading),
        if (summary.questions.isEmpty) Text(l.dashNoQuestions),
        for (final q in summary.questions)
          QuestionTile(question: q, patientId: patientId),
      ],
    );
  }
}
