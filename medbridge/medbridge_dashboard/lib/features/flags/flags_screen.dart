import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';

import '../../data/dashboard_data.dart';
import '../common/actions_ui.dart';
import '../common/async_body.dart';

/// Red and amber results across linked patients, red first.
class FlagsScreen extends ConsumerWidget {
  const FlagsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    return AsyncBody(
      value: ref.watch(flaggedProvider),
      onRetry: () => ref.invalidate(flaggedProvider),
      builder: (flags) => flags.isEmpty
          ? Center(child: Text(l.dashNoFlags, textAlign: TextAlign.center))
          : RefreshIndicator(
              onRefresh: () => ref.refresh(flaggedProvider.future),
              child: ListView.separated(
                itemCount: flags.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final f = flags[i];
                  return ScanResultTile(
                    patientId: f.patientId,
                    patientName: f.patientName,
                    reconId: f.reconId,
                    name: f.scanName,
                    status: f.status,
                    sev: f.sev,
                    reason: f.reason,
                    resolvedNote: f.resolvedNote,
                  );
                },
              ),
            ),
    );
  }
}
