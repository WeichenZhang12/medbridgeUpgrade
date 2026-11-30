import 'package:material_ui/material_ui.dart';

import 'package:med_ui/src/l10n_gen/med_localizations.dart';
import 'package:med_ui/src/theme/med_colors.dart';
import 'package:med_ui/src/theme/med_dims.dart';

/// One group of demo accounts on the sign-in screen.
typedef DemoAccountGroup = ({String heading, List<String> emails});

/// Sign-in notice for the GitHub Pages browser demo: explains that nothing
/// leaves the browser, shows the fixed code and the demo accounts, and
/// offers a reset. Only shown in the browser-demo build.
class DemoSignInNotice extends StatelessWidget {
  /// Creates the notice.
  const DemoSignInNotice({
    required this.code,
    required this.groups,
    required this.onReset,
    super.key,
  });

  /// The fixed sign-in code.
  final String code;

  /// Accounts to show, grouped.
  final List<DemoAccountGroup> groups;

  /// Wipes the demo data.
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    final c = MedColors.of(context);
    final d = MedDims.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsetsDirectional.all(d.gapM),
      decoration: BoxDecoration(
        color: c.infoContainer,
        borderRadius: BorderRadius.circular(d.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.science_outlined, color: c.info),
              SizedBox(width: d.gapS),
              Expanded(
                child: Text(
                  l.demoTitle,
                  style: text.titleMedium?.copyWith(color: c.info),
                ),
              ),
            ],
          ),
          SizedBox(height: d.gapS),
          Text(l.demoBody(code), style: TextStyle(color: c.info)),
          for (final g in groups) ...[
            SizedBox(height: d.gapS),
            Text(
              g.heading,
              style: text.labelLarge?.copyWith(color: c.info),
            ),
            for (final e in g.emails)
              SelectableText(e, style: TextStyle(color: c.info)),
          ],
          SizedBox(height: d.gapS),
          TextButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt),
            label: Text(l.demoReset),
          ),
        ],
      ),
    );
  }
}
