import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

import '../../data/app_data.dart';
import '../../data/med_repository.dart';

/// Plan actions the patient is meant to take, so can decline (F12).
const declinableActions = {'keep', 'change', 'start'};

/// Reasons, as stored on the server, in the order they are offered.
const declineReasons = ['side_effects', 'cost', 'not_needed', 'other'];

/// A stored reason → its patient-facing label.
String declineReasonLabel(String reason, MedL10n l) => switch (reason) {
  'side_effects' => l.declineReasonSideEffects,
  'cost' => l.declineReasonCost,
  'not_needed' => l.declineReasonNotNeeded,
  _ => l.declineReasonOther,
};

/// F12: "I don't plan to take this". Asks why, shows one calm caution, and
/// tells the care team. The plan itself is never changed.
Future<void> showDeclineSheet(
  BuildContext context,
  WidgetRef ref,
  PlanItemRow item,
) async {
  final l = MedL10n.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (c) => _DeclineSheet(item: item),
  );
  if (saved != true) return;
  refreshAll(ref);
  messenger.showSnackBar(SnackBar(content: Text(l.declineSaved)));
}

/// "I'll take it again": reminders resume; the care team keeps the history.
Future<void> undoDecline(
  BuildContext context,
  WidgetRef ref,
  MedDecline decline,
) async {
  final l = MedL10n.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(repositoryProvider).undoDecline(decline.id!);
    refreshAll(ref);
    messenger.showSnackBar(SnackBar(content: Text(l.declineUndone)));
  } on Exception {
    messenger.showSnackBar(SnackBar(content: Text(l.errorGeneric)));
  }
}

class _DeclineSheet extends ConsumerStatefulWidget {
  const _DeclineSheet({required this.item});
  final PlanItemRow item;

  @override
  ConsumerState<_DeclineSheet> createState() => _DeclineSheetState();
}

class _DeclineSheetState extends ConsumerState<_DeclineSheet> {
  final _note = TextEditingController();
  String? _reason;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final reason = _reason;
    if (reason == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(repositoryProvider)
          .decline(widget.item.id!, reason, note: _note.text);
      if (mounted) Navigator.pop(context, true);
    } on Exception {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = MedL10n.of(context).errorGeneric;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final c = MedColors.of(context);
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: d.gapM,
          end: d.gapM,
          top: d.gapM,
          bottom: d.gapM + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.item.name, style: t.titleMedium),
              SizedBox(height: d.gapXs),
              Text(l.declineTitle, style: t.headlineSmall),
              SizedBox(height: d.gapS),
              for (final r in declineReasons)
                Semantics(
                  inMutuallyExclusiveGroup: true,
                  selected: _reason == r,
                  child: ListTile(
                    minTileHeight: d.minTarget,
                    leading: Icon(
                      _reason == r
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: c.brand,
                    ),
                    title: Text(declineReasonLabel(r, l)),
                    onTap: _busy ? null : () => setState(() => _reason = r),
                  ),
                ),
              SizedBox(height: d.gapS),
              TextField(
                controller: _note,
                enabled: !_busy,
                minLines: 1,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(labelText: l.declineNoteHint),
              ),
              SizedBox(height: d.gapS),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: c.amber),
                  SizedBox(width: d.gapS),
                  Expanded(child: Text(l.declineCaution)),
                ],
              ),
              if (_error != null) ...[
                SizedBox(height: d.gapS),
                Text(_error!, style: TextStyle(color: c.red)),
              ],
              SizedBox(height: d.gapM),
              BigButton(
                label: l.declineConfirm,
                icon: Icons.send,
                onPressed: _reason == null || _busy ? null : _save,
              ),
              SizedBox(height: d.gapS),
              BigButton(
                label: l.cancel,
                secondary: true,
                onPressed: _busy ? null : () => Navigator.pop(context, false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
