import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_core/med_core.dart' as core;
import 'package:med_ui/med_ui.dart';
import 'package:medbridge/core/app_settings.dart';
import 'package:medbridge/data/med_repository.dart';
import 'package:medbridge/features/my_meds/my_meds_screen.dart';
import 'package:medbridge/features/questions/questions_screen.dart';
import 'package:medbridge/features/today/today_model.dart';
import 'package:medbridge/features/today/today_screen.dart';
import 'package:medbridge_client/medbridge_client.dart';

final _patient = Patient(
  id: 1,
  userId: UuidValue.fromString('00000000-0000-4000-8000-000000000001'),
  firstName: 'R. Doe',
);

PlanItemRow _item(int id, String action, String name, String sig) =>
    PlanItemRow(
      id: id,
      planId: 10,
      itemKey: 'i$id',
      action: action,
      name: name,
      ingsJson: '["$name"]',
      strength: '10 mg',
      form: 'tablet',
      sigRaw: sig,
      src: '$name 10 mg tablet',
      conf: 0.95,
    );

final _plan = PlanView(
  plan: DischargePlan(id: 10, patientId: 1, status: PlanStatus.unverified),
  items: [
    _item(1, 'start', 'losartan', 'Take 1 tab PO daily'),
    _item(2, 'stop', 'lisinopril', ''),
    _item(3, 'change', 'metoprolol', 'Take 1 tab PO daily'),
    _item(4, 'keep', 'atorvastatin', 'Take 1 tab PO QHS'),
  ],
);

final _history = [
  ScanHistoryEntry(
    scan: BottleScan(
      id: 1,
      patientId: 1,
      name: 'lisinopril 10 mg',
      ingsJson: '["lisinopril"]',
      strength: '10 mg',
      form: 'tablet',
      sigRaw: '',
      ocrText: '',
      conf: 0.95,
      confirmed: true,
    ),
    recon: ReconRow(
      id: 101,
      scanId: 1,
      planItemId: 2,
      itemKey: 'i2',
      status: 'stop',
      reason: 'PLAN_STOP',
      sev: 'red',
      ruleVersion: 'test',
    ),
  ),
];

/// Repository fake: canned server data, no network.
class FakeMedRepository extends MedRepository {
  FakeMedRepository({this.plan_, this.questions_ = const []})
    : super(Client('http://localhost:8080/'));

  final PlanView? plan_;
  final List<Question> questions_;

  @override
  Future<MeView> me() async => MeView(
    patient: _patient,
    roles: const ['patient'],
    linkedPatients: const [],
  );

  @override
  Future<PlanView?> plan({int? patientId}) async => plan_;

  @override
  Future<List<ScanHistoryEntry>> history({int? patientId}) async =>
      plan_ == null ? const [] : _history;

  @override
  Future<List<ScheduleView>> schedule({int? patientId}) async => const [];

  @override
  Future<List<Question>> questions({int? patientId}) async => questions_;
}

Future<void> pumpScreen(
  WidgetTester t,
  Widget screen,
  FakeMedRepository repo,
) async {
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        repositoryProvider.overrideWithValue(repo),
        initialSettingsProvider.overrideWithValue(
          const AppSettings(lang: core.Lang.en, onboarded: true),
        ),
      ],
      child: MaterialApp(
        theme: buildMedTheme(MedThemeVariant.light),
        localizationsDelegates: medLocalizationsDelegates,
        supportedLocales: MedL10n.supportedLocales,
        home: Scaffold(body: screen),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Today with no plan shows the start-here empty state', (t) async {
    await pumpScreen(t, const TodayScreen(), FakeMedRepository());
    expect(find.textContaining('Scan your discharge papers'), findsWidgets);
  });

  testWidgets('My meds counts checked bottles and lists pharmacy pick-ups', (
    t,
  ) async {
    await pumpScreen(t, const MyMedsScreen(), FakeMedRepository(plan_: _plan));
    expect(find.text('1 of 4 bottles checked'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Pick up from pharmacy'), 200);
    // New and changed medicines with no bottle scanned yet.
    expect(find.widgetWithText(ListTile, 'losartan'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'metoprolol'), findsOneWidget);
  });

  testWidgets('Questions marks auto items and shows care-team answers', (
    t,
  ) async {
    final repo = FakeMedRepository(
      plan_: _plan,
      questions_: [
        Question(
          id: 1,
          patientId: 1,
          text: 'Lisinopril was stopped',
          source: 'auto',
        ),
        Question(
          id: 2,
          patientId: 1,
          text: 'Can I take it with food?',
          source: 'patient',
          status: QuestionStatus.answered,
          answer: 'Yes, with or without food.',
        ),
      ],
    );
    await pumpScreen(t, const QuestionsScreen(), repo);
    expect(find.text('Lisinopril was stopped'), findsOneWidget);
    expect(find.textContaining('Added for you'), findsOneWidget);
    expect(find.textContaining('Yes, with or without food.'), findsOneWidget);
  });

  group('todaysDoses', () {
    ScheduleView view(
      int id,
      String slots, {
      bool active = true,
      bool prn = false,
    }) => ScheduleView(
      schedule: DoseSchedule(
        id: id,
        planItemId: id,
        slotsJson: slots,
        prn: prn,
        active: active,
      ),
      item: _plan.items[id - 1],
      events: const [],
    );

    test('only active, scheduled (non-PRN) medicines get doses', () {
      final doses = todaysDoses(
        [
          view(1, '["morning"]'),
          view(2, '["morning"]', active: false), // stopped / held: suspended
          view(3, '["morning","evening"]'),
          view(4, '[]', prn: true), // as needed: no reminders
        ],
        const {},
        nowLocal: DateTime(2026, 11, 28, 6),
      );
      expect(doses.map((d) => d.item.name), [
        'losartan',
        'metoprolol',
        'metoprolol',
      ]);
    });

    test('an optimistic Taken overlays the logged state', () {
      final views = [view(1, '["morning"]')];
      final first = todaysDoses(
        views,
        const {},
        nowLocal: DateTime(2026, 11, 28, 6),
      ).single;
      final again = todaysDoses(views, {
        first.key: DoseState.taken,
      }, nowLocal: DateTime(2026, 11, 28, 6)).single;
      expect(first.state, isNull);
      expect(again.state, DoseState.taken);
    });
  });
}
