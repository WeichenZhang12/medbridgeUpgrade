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

PlanItemRow _item(
  int id,
  String action,
  String name,
  String sig, [
  String classIdsJson = '[]',
]) =>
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
      classIdsJson: classIdsJson,
    );

final _plan = PlanView(
  plan: DischargePlan(id: 10, patientId: 1, status: PlanStatus.unverified),
  items: [
    _item(1, 'start', 'losartan', 'Take 1 tab PO daily', '["C09CA"]'),
    _item(2, 'stop', 'lisinopril', '', '["C09AA"]'),
    _item(3, 'change', 'metoprolol', 'Take 1 tab PO daily', '["C07AB"]'),
    _item(4, 'keep', 'atorvastatin', 'Take 1 tab PO QHS', '["C10AA","C10BX"]'),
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
  FakeMedRepository({
    this.plan_,
    this.questions_ = const [],
    this.schedule_ = const [],
    List<MedDecline>? declines,
    this.caregiver = false,
  }) : declines_ = declines ?? [],
       super(Client('http://localhost:8080/'));

  final PlanView? plan_;
  final List<Question> questions_;
  final List<ScheduleView> schedule_;
  final List<MedDecline> declines_;
  final bool caregiver;

  /// `decline` calls made by the UI: (planItemId, reason, note).
  final declineCalls = <(int, String, String?)>[];

  @override
  Future<MeView> me() async => caregiver
      ? MeView(
          roles: const ['caregiver'],
          linkedPatients: [_patient],
        )
      : MeView(
          patient: _patient,
          roles: const ['patient'],
          linkedPatients: const [],
        );

  @override
  Future<PlanView?> plan({int? patientId}) async => plan_;

  @override
  Future<List<ScanHistoryEntry>> history({int? patientId}) async =>
      plan_ == null ? const [] : history_;

  /// Scan history served while a plan exists.
  List<ScanHistoryEntry> history_ = _history;

  @override
  Future<List<ScheduleView>> schedule({int? patientId}) async => schedule_;

  @override
  Future<List<MedDecline>> declines({int? patientId}) async => declines_;

  @override
  Future<MedDecline> decline(
    int planItemId,
    String reason, {
    String? note,
  }) async {
    declineCalls.add((planItemId, reason, note));
    final d = MedDecline(
      id: 900 + declineCalls.length,
      patientId: 1,
      planItemId: planItemId,
      reason: reason,
      note: note,
    );
    declines_.add(d);
    return d;
  }

  @override
  Future<MedDecline> undoDecline(int declineId) async {
    final d = declines_.firstWhere((x) => x.id == declineId);
    declines_.remove(d);
    return d.copyWith(undoneAt: DateTime.now());
  }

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
    // The med cards grew (F12 button), so the list may sit partly offstage.
    expect(
      find.widgetWithText(ListTile, 'losartan', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ListTile, 'metoprolol', skipOffstage: false),
      findsOneWidget,
    );
  });

  group('F13: My meds grouped by use', () {
    double top(WidgetTester t, String text) =>
        t.getTopLeft(find.text(text, skipOffstage: false).first).dy;

    testWidgets('red first, then plain-language groups', (t) async {
      t.view
        ..physicalSize = const Size(800, 4000)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pumpScreen(
        t,
        const MyMedsScreen(),
        FakeMedRepository(plan_: _plan),
      );
      // The red lisinopril result keeps its place at the top (A13.2 #2).
      expect(find.text('1 medicine needs attention'), findsOneWidget);
      expect(find.text('Blood pressure'), findsOneWidget);
      expect(find.text('Cholesterol'), findsOneWidget);
      expect(find.textContaining('often used for'), findsOneWidget);
      expect(top(t, 'lisinopril'), lessThan(top(t, 'Blood pressure')));
      expect(top(t, 'Blood pressure'), lessThan(top(t, 'losartan')));
      expect(top(t, 'metoprolol'), lessThan(top(t, 'Cholesterol')));
      expect(top(t, 'Cholesterol'), lessThan(top(t, 'atorvastatin')));
    });

    testWidgets('no red results: no attention list', (t) async {
      await pumpScreen(
        t,
        const MyMedsScreen(),
        FakeMedRepository(plan_: _plan)..history_ = const [],
      );
      expect(find.textContaining('need attention'), findsNothing);
      expect(find.textContaining('needs attention'), findsNothing);
    });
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

  group('F12: "I don\'t plan to take this"', () {
    MedDecline declined(int itemId, String reason) => MedDecline(
      id: 77,
      patientId: 1,
      planItemId: itemId,
      reason: reason,
    );

    testWidgets('offered on medicines to take, not on stopped ones', (
      t,
    ) async {
      await pumpScreen(
        t,
        const MyMedsScreen(),
        FakeMedRepository(plan_: _plan),
      );
      // start, change, keep — not stop.
      expect(
        find.text("I don't plan to take this", skipOffstage: false),
        findsNWidgets(3),
      );
    });

    testWidgets('a reason is required, then the care team is told', (
      t,
    ) async {
      final repo = FakeMedRepository(plan_: _plan);
      await pumpScreen(t, const MyMedsScreen(), repo);
      await t.tap(find.text("I don't plan to take this").first);
      await t.pumpAndSettle();
      expect(find.text("Why don't you plan to take it?"), findsOneWidget);
      expect(
        find.textContaining('not safe to stop all at once'),
        findsOneWidget,
      );
      final send = find.widgetWithText(BigButton, 'Tell my care team');
      await t.tap(send);
      await t.pumpAndSettle();
      expect(repo.declineCalls, isEmpty);
      await t.tap(find.text('Side effects'));
      await t.enterText(find.byType(TextField), 'dizzy');
      await t.pump();
      await t.tap(send);
      await t.pumpAndSettle();
      expect(repo.declineCalls.single.$2, 'side_effects');
      expect(repo.declineCalls.single.$3, 'dizzy');
      expect(find.text('Your care team was told.'), findsOneWidget);
    });

    testWidgets('a standing decline shows the notice and an undo', (t) async {
      final repo = FakeMedRepository(
        plan_: _plan,
        declines: [declined(4, 'cost')],
      );
      await pumpScreen(t, const MyMedsScreen(), repo);
      await t.scrollUntilVisible(find.text("I'll take it again"), 200);
      expect(find.textContaining('You chose not to take this'), findsOneWidget);
      expect(find.textContaining('Reason: It costs too much'), findsOneWidget);
      expect(
        find.text("I don't plan to take this", skipOffstage: false),
        findsNWidgets(2),
      );
      await t.ensureVisible(find.text("I'll take it again"));
      await t.pumpAndSettle();
      await t.tap(find.text("I'll take it again"));
      await t.pumpAndSettle();
      expect(repo.declines_, isEmpty);
      expect(find.text('Reminders are back on.'), findsOneWidget);
    });

    testWidgets('the care team asks to keep taking it; "OK" undoes', (
      t,
    ) async {
      final repo = FakeMedRepository(
        plan_: _plan,
        declines: [
          declined(4, 'not_needed').copyWith(
            response: 'keep_taking',
            responseNote: 'It protects your heart.',
          ),
        ],
      );
      await pumpScreen(t, const MyMedsScreen(), repo);
      final ok = find.text("OK, I'll take it");
      await t.scrollUntilVisible(ok, 200);
      expect(
        find.text(
          'Your care team asks you to keep taking this: It protects your heart.',
        ),
        findsOneWidget,
      );
      expect(find.text("I'll take it again"), findsNothing);
      await t.ensureVisible(ok);
      await t.pumpAndSettle();
      await t.tap(ok);
      await t.pumpAndSettle();
      expect(repo.declines_, isEmpty);
    });

    testWidgets('caregivers see it read-only', (t) async {
      final repo = FakeMedRepository(
        plan_: _plan,
        declines: [declined(4, 'cost')],
        caregiver: true,
      );
      await pumpScreen(t, const MyMedsScreen(), repo);
      expect(
        find.textContaining('You chose not to take this', skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.text("I don't plan to take this", skipOffstage: false),
        findsNothing,
      );
      expect(
        find.text("I'll take it again", skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('Today explains why a declined medicine has no doses', (
      t,
    ) async {
      final repo = FakeMedRepository(
        plan_: _plan,
        declines: [declined(4, 'side_effects')],
        schedule_: [
          ScheduleView(
            schedule: DoseSchedule(
              id: 4,
              planItemId: 4,
              slotsJson: '["bedtime"]',
              prn: false,
              active: false,
            ),
            item: _plan.items[3],
            events: const [],
          ),
        ],
      );
      await pumpScreen(t, const TodayScreen(), repo);
      expect(find.widgetWithText(ListTile, 'atorvastatin'), findsOneWidget);
      expect(find.textContaining('You chose not to take this'), findsOneWidget);
    });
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
