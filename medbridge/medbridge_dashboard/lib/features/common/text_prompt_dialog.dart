import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';

/// Asks for one line of text (an answer or a review note).
/// Returns the trimmed text, or `null` when dismissed or cancelled. With
/// [optional], an empty field is allowed and returns `''`.
Future<String?> promptForText(
  BuildContext context, {
  required String title,
  required String fieldLabel,
  required String confirmLabel,
  String? quote,
  bool optional = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextPromptDialog(
      title: title,
      fieldLabel: fieldLabel,
      confirmLabel: confirmLabel,
      contextText: quote,
      optional: optional,
    ),
  );
}

class _TextPromptDialog extends StatefulWidget {
  const _TextPromptDialog({
    required this.title,
    required this.fieldLabel,
    required this.confirmLabel,
    this.contextText,
    this.optional = false,
  });

  final String title;
  final String fieldLabel;
  final String confirmLabel;
  final String? contextText;
  final bool optional;

  @override
  State<_TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<_TextPromptDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty && !widget.optional) {
      setState(() => _error = MedL10n.of(context).dashWriteSomething);
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: d.maxContentWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.contextText != null) ...[
              SourceQuote(text: widget.contextText!),
              SizedBox(height: d.gapM),
            ],
            TextField(
              controller: _controller,
              autofocus: true,
              minLines: 2,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: widget.fieldLabel,
                errorText: _error,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
