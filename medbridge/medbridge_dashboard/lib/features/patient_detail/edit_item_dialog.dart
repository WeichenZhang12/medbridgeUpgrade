import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

import '../../data/dashboard_data.dart';
import '../../data/plan_edit.dart';
import 'patient_screen.dart';
import 'plan_verify_view.dart';

/// Opens the pharmacist edit dialog for one extracted plan item.
Future<void> showEditItemDialog(
  BuildContext context, {
  required PlanItemRow item,
  required int patientId,
}) => showDialog<void>(
  context: context,
  builder: (_) => _EditItemDialog(item: item, patientId: patientId),
);

class _EditItemDialog extends ConsumerStatefulWidget {
  const _EditItemDialog({required this.item, required this.patientId});
  final PlanItemRow item;
  final int patientId;

  @override
  ConsumerState<_EditItemDialog> createState() => _EditItemDialogState();
}

class _EditItemDialogState extends ConsumerState<_EditItemDialog> {
  late String _action = widget.item.action;
  late final _strength = TextEditingController(text: widget.item.strength);
  late final _sig = TextEditingController(text: widget.item.sigRaw);
  late final _holdNote = TextEditingController(
    text: widget.item.holdNote ?? '',
  );
  String? _strengthError;
  String? _saveError;
  bool _saving = false;

  @override
  void dispose() {
    _strength.dispose();
    _sig.dispose();
    _holdNote.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = MedL10n.of(context);
    final edit = PlanItemEdit(
      action: _action,
      strength: _strength.text,
      sigRaw: _sig.text,
      holdNote: _holdNote.text.trim().isEmpty ? null : _holdNote.text,
    );
    if (validateEdit(edit) == PlanEditProblem.strengthUnreadable) {
      setState(() => _strengthError = l.dashStrengthUnreadable);
      return;
    }
    final navigator = Navigator.of(context);
    setState(() {
      _saving = true;
      _strengthError = null;
      _saveError = null;
    });
    try {
      await ref
          .read(actionsProvider)
          .editItem(
            widget.patientId,
            widget.item.id!,
            editedInput(widget.item, edit),
          );
      navigator.pop();
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = saveErrorText(e, l);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    return AlertDialog(
      title: Text(l.dashEditItem),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: d.maxContentWidth),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SourceQuote(text: widget.item.src),
              SizedBox(height: d.gapM),
              Text(
                '${l.dashMedicine}: ${widget.item.name}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                l.dashNameLocked,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: d.gapM),
              DropdownButtonFormField<String>(
                initialValue: _action,
                decoration: InputDecoration(labelText: l.dashAction),
                items: [
                  for (final a in const [
                    'start',
                    'change',
                    'keep',
                    'hold',
                    'stop',
                  ])
                    DropdownMenuItem(value: a, child: Text(actionLabel(a, l))),
                ],
                onChanged: (v) => setState(() => _action = v ?? _action),
              ),
              TextField(
                controller: _strength,
                decoration: InputDecoration(
                  labelText: l.dashStrength,
                  errorText: _strengthError,
                ),
              ),
              TextField(
                controller: _sig,
                decoration: InputDecoration(labelText: l.dashDirections),
              ),
              if (_action == 'hold')
                TextField(
                  controller: _holdNote,
                  decoration: InputDecoration(labelText: l.dashHoldNote),
                ),
              if (_saveError != null) ...[
                SizedBox(height: d.gapM),
                Text(
                  _saveError!,
                  style: TextStyle(color: MedColors.of(context).red),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? SizedBox.square(
                  dimension: d.iconS,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.save),
        ),
      ],
    );
  }
}
