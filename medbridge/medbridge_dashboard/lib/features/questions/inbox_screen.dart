import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';

import '../../data/dashboard_data.dart';
import '../common/actions_ui.dart';
import '../common/async_body.dart';

/// Questions across linked patients, open first. Answers show up in the app.
class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    return AsyncBody(
      value: ref.watch(inboxProvider),
      onRetry: () => ref.invalidate(inboxProvider),
      builder: (items) => items.isEmpty
          ? Center(child: Text(l.dashNoQuestions))
          : RefreshIndicator(
              onRefresh: () => ref.refresh(inboxProvider.future),
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) => QuestionTile(
                  question: items[i].question,
                  patientId: items[i].question.patientId,
                  patientName: items[i].patientName,
                ),
              ),
            ),
    );
  }
}
