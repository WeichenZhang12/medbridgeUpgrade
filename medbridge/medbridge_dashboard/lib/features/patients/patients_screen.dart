import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_core/med_core.dart';
import 'package:med_ui/med_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

import '../../core/providers.dart';
import '../../data/dashboard_data.dart';
import '../common/async_body.dart';

/// Linked patients, red-first, with red / amber counts as text + icon.
class PatientsScreen extends ConsumerWidget {
  const PatientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final query = ref.watch(patientQueryProvider);
    return Column(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.all(d.gapM),
          child: const _SearchField(),
        ),
        Expanded(
          child: AsyncBody(
            value: ref.watch(visiblePatientsProvider),
            onRetry: () => ref.invalidate(patientsProvider),
            builder: (patients) {
              if (patients.isNotEmpty) return _PatientList(patients: patients);
              final all = ref.watch(patientsProvider).value ?? const [];
              if (all.isEmpty) return _Message(text: l.dashNoPatients);
              return _NoMatch(query: query);
            },
          ),
        ),
      ],
    );
  }
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  late final _controller = TextEditingController(
    text: ref.read(patientQueryProvider),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keep the field in step when the query is cleared elsewhere.
    ref.listen(patientQueryProvider, (_, next) {
      if (_controller.text != next) _controller.text = next;
    });
    return TextField(
      controller: _controller,
      decoration: InputDecoration(
        labelText: MedL10n.of(context).dashSearch,
        prefixIcon: const Icon(Icons.search),
      ),
      onChanged: ref.read(patientQueryProvider.notifier).set,
    );
  }
}

class _PatientList extends ConsumerWidget {
  const _PatientList({required this.patients});
  final List<PatientSummary> patients;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final density = densityFor(ref.watch(compactRowsProvider));
    return RefreshIndicator(
      onRefresh: () => ref.refresh(patientsProvider.future),
      child: ListView.separated(
        itemCount: patients.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, i) => _PatientRow(p: patients[i], density: density),
      ),
    );
  }
}

class _PatientRow extends StatelessWidget {
  const _PatientRow({required this.p, required this.density});
  final PatientSummary p;
  final VisualDensity density;

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    final verified = p.planStatus == 'verified';
    final details = [
      if (p.birthYear != null) l.dashBorn(p.birthYear!),
      if (p.planId == null)
        l.dashNoPlan
      else
        (verified ? l.verified : l.unverified),
      l.dashOpenQuestions(p.openQuestions),
      if (p.declinedCount > 0) l.dashDeclinedCount(p.declinedCount),
    ].join(' · ');
    return ListTile(
      visualDensity: density,
      title: Text(p.firstName, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(details),
      trailing: Wrap(
        spacing: MedDims.of(context).gapS,
        children: [
          if (p.redCount > 0)
            _CountBadge(sev: Severity.red, text: l.redCount(p.redCount)),
          if (p.amberCount > 0)
            _CountBadge(sev: Severity.amber, text: l.amberCount(p.amberCount)),
        ],
      ),
      onTap: () => context.go('/patients/${p.patientId}'),
    );
  }
}

/// Count badge: icon + text + color (never color alone).
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.sev, required this.text});
  final Severity sev;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = MedColors.of(context);
    final d = MedDims.of(context);
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: d.gapS,
        vertical: d.gapXs,
      ),
      decoration: BoxDecoration(
        color: sev.bg(c),
        borderRadius: BorderRadius.circular(d.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(sev.icon, color: sev.fg(c), size: d.iconS),
          SizedBox(width: d.gapXs),
          Text(
            text,
            style: TextStyle(color: sev.fg(c), fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _NoMatch extends ConsumerWidget {
  const _NoMatch({required this.query});
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = MedL10n.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.dashNoMatch(query),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          TextButton(
            onPressed: () => ref.read(patientQueryProvider.notifier).set(''),
            child: Text(l.dashClearSearch),
          ),
        ],
      ),
    );
  }
}

/// A centered plain message (empty states).
class _Message extends StatelessWidget {
  const _Message({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsetsDirectional.all(MedDims.of(context).gapL),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
  );
}
