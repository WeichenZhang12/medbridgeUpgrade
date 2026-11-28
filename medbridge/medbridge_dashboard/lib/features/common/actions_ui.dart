import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_core/med_core.dart';
import 'package:med_ui/med_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

import '../../core/providers.dart';
import '../../data/dashboard_data.dart';
import '../patient_detail/patient_screen.dart';
import 'text_prompt_dialog.dart';

/// One reconciliation result: status as icon + word + color, the rule
/// reason, and "Mark reviewed" for unresolved red / amber results.
class ScanResultTile extends ConsumerWidget {
  const ScanResultTile({
    required this.patientId,
    required this.reconId,
    required this.name,
    required this.status,
    required this.sev,
    required this.reason,
    this.resolvedNote,
    this.patientName,
    super.key,
  });

  final int patientId;
  final int reconId;
  final String name;
  final String status;
  final String sev;
  final String reason;
  final String? resolvedNote;
  final String? patientName;

  Future<void> _resolve(BuildContext context, WidgetRef ref) async {
    final l = MedL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final note = await promptForText(
      context,
      title: l.resolve,
      fieldLabel: l.dashReviewNote,
      confirmLabel: l.resolve,
      quote: '$name — $reason',
    );
    if (note == null) return; // dismissed
    try {
      await ref.read(actionsProvider).resolveFlag(patientId, reconId, note);
      messenger.showSnackBar(SnackBar(content: Text(l.dashSaved)));
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(saveErrorText(e, l))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final severity = SeverityView.parse(sev);
    final flagged = severity == Severity.red || severity == Severity.amber;
    return ListTile(
      visualDensity: densityFor(ref.watch(compactRowsProvider)),
      leading: SeverityBadge(
        sev: severity,
        status: ReconStatusView.parse(status),
      ),
      title: Text(patientName == null ? name : '$patientName — $name'),
      subtitle: Text(
        resolvedNote == null
            ? reason
            : '$reason\n${l.dashReviewed(resolvedNote!)}',
      ),
      trailing: flagged && resolvedNote == null
          ? OutlinedButton(
              onPressed: () => _resolve(context, ref),
              child: Text(l.resolve),
            )
          : null,
    );
  }
}

/// One question with its answer, or an Answer button while open.
class QuestionTile extends ConsumerWidget {
  const QuestionTile({
    required this.question,
    required this.patientId,
    this.patientName,
    super.key,
  });

  final Question question;
  final int patientId;
  final String? patientName;

  Future<void> _answer(BuildContext context, WidgetRef ref) async {
    final l = MedL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final text = await promptForText(
      context,
      title: l.answer,
      fieldLabel: l.dashYourAnswer,
      confirmLabel: l.answer,
      quote: question.text,
    );
    if (text == null) return; // dismissed
    try {
      await ref.read(actionsProvider).answer(patientId, question.id!, text);
      messenger.showSnackBar(SnackBar(content: Text(l.dashSaved)));
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(saveErrorText(e, l))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final open = question.status == QuestionStatus.open;
    final lines = [
      if (question.source == 'auto') l.dashAutoQuestion,
      if (question.answer != null)
        '${l.answered}: ${question.answer}'
      else
        l.waitingForAnswer,
    ];
    return ListTile(
      visualDensity: densityFor(ref.watch(compactRowsProvider)),
      leading: Icon(open ? Icons.help_outline : Icons.check_circle_outline),
      title: Text(
        patientName == null ? question.text : '$patientName — ${question.text}',
      ),
      subtitle: Text(lines.join('\n')),
      trailing: open
          ? FilledButton(
              onPressed: () => _answer(context, ref),
              child: Text(l.answer),
            )
          : null,
    );
  }
}
