import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';
import 'package:medbridge_dashboard/app.dart';
import 'package:medbridge_dashboard/core/idle_timeout.dart';
import 'package:medbridge_dashboard/core/providers.dart';
import 'package:medbridge_dashboard/data/dashboard_repository.dart';

import 'support/fake_repository.dart';

Future<FakeDashboardRepository> pumpDashboard(
  WidgetTester t, {
  List<String> roles = const ['pharmacist'],
  Size size = const Size(1280, 900),
  bool failMe = false,
  List<MedDecline> declines = const [],
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final repo = FakeDashboardRepository(roles: roles)
    ..failMe = failMe
    ..declines.addAll(declines);
  await t.pumpWidget(
    ProviderScope(
      retry: (_, _) => null, // as in bootstrap()
      overrides: [repositoryProvider.overrideWithValue(repo)],
      child: const DashboardApp(),
    ),
  );
  await t.pumpAndSettle();
  return repo;
}

Future<void> openRDoe(WidgetTester t) async {
  await t.tap(find.text('R. Doe'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('patient list is red-first with counts as text', (t) async {
    await pumpDashboard(t);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('3 red'), findsOneWidget);
    expect(find.text('1 amber'), findsOneWidget);
    expect(find.textContaining('4 open questions'), findsOneWidget);
    final doe = t.getTopLeft(find.text('R. Doe')).dy;
    final smith = t.getTopLeft(find.text('J. Smith')).dy;
    expect(doe, lessThan(smith));
  });

  testWidgets('narrow windows get a bottom navigation bar', (t) async {
    await pumpDashboard(t, size: const Size(400, 800));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('search filters, and a miss offers to clear it', (t) async {
    await pumpDashboard(t);
    await t.enterText(find.byType(TextField), 'zz');
    await t.pumpAndSettle();
    expect(find.text('No patients match "zz".'), findsOneWidget);
    await t.tap(find.text('Clear search'));
    await t.pumpAndSettle();
    expect(find.text('R. Doe'), findsOneWidget);
    expect(find.text('J. Smith'), findsOneWidget);
  });

  testWidgets('pharmacist verifies the B10 plan', (t) async {
    final repo = await pumpDashboard(t);
    await openRDoe(t);
    expect(find.text('Allergies: penicillin'), findsOneWidget);
    expect(find.textContaining('losartan'), findsWidgets);
    await t.scrollUntilVisible(
      find.text('Follow up with Dr. Lee in 1 week'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Follow up with Dr. Lee in 1 week'), findsOneWidget);
    await t.tap(find.widgetWithText(FilledButton, 'Verify'));
    await t.pumpAndSettle();
    expect(repo.planStatus, PlanStatus.verified);
    expect(find.text('Checked by a pharmacist'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Verify'), findsNothing);
  });

  testWidgets('the plan is grouped by use (F13)', (t) async {
    await pumpDashboard(t, size: const Size(1280, 3000));
    await openRDoe(t);
    double top(String text) =>
        t.getTopLeft(find.textContaining(text).first).dy;
    expect(find.text('Blood pressure'), findsOneWidget);
    expect(find.text('Cholesterol'), findsOneWidget);
    expect(find.text('Blood sugar (diabetes)'), findsOneWidget);
    // Group order, with plan order kept inside a group.
    expect(top('Blood pressure'), lessThan(top('— losartan')));
    expect(top('— losartan'), lessThan(top('— lisinopril')));
    expect(top('— metoprolol'), lessThan(top('Cholesterol')));
    expect(top('Cholesterol'), lessThan(top('— atorvastatin')));
    expect(top('— atorvastatin'), lessThan(top('Blood sugar (diabetes)')));
    expect(top('Blood sugar (diabetes)'), lessThan(top('— metformin')));
  });

  testWidgets('a patient decline (F12) shows on the list and the plan', (
    t,
  ) async {
    await pumpDashboard(
      t,
      declines: [
        MedDecline(
          id: 5,
          patientId: B10.patientId,
          planItemId: 4,
          reason: 'side_effects',
          note: 'dizzy',
        ),
      ],
    );
    expect(find.textContaining('1 medicine declined'), findsOneWidget);
    await openRDoe(t);
    expect(
      find.textContaining('Patient chose not to take this: Side effects — "dizzy"'),
      findsOneWidget,
    );
  });

  group('F12 care-team response', () {
    final atorvaDecline = MedDecline(
      id: 5,
      patientId: B10.patientId,
      planItemId: 4,
      reason: 'not_needed',
    );

    testWidgets('pharmacist: three buttons; keep taking needs a reason', (
      t,
    ) async {
      final repo = await pumpDashboard(t, declines: [atorvaDecline]);
      await openRDoe(t);
      expect(find.text('Ask to keep taking'), findsOneWidget);
      expect(find.text('Agree to stop'), findsOneWidget);
      expect(find.text('Mark as contacted'), findsOneWidget);
      await t.ensureVisible(find.text('Ask to keep taking'));
      await t.pumpAndSettle();
      await t.tap(find.text('Ask to keep taking'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Send'));
      await t.pumpAndSettle();
      expect(find.text('Write something first.'), findsOneWidget);
      expect(repo.responses, isEmpty);
      await t.enterText(find.byType(TextField).last, 'It protects your heart.');
      await t.tap(find.widgetWithText(FilledButton, 'Send'));
      await t.pumpAndSettle();
      expect(repo.responses.single, (5, 'keep_taking', 'It protects your heart.'));
      expect(
        find.textContaining('Care team asked to keep taking: It protects your heart.'),
        findsOneWidget,
      );
    });

    testWidgets('agree to stop works with no note', (t) async {
      final repo = await pumpDashboard(t, declines: [atorvaDecline]);
      await openRDoe(t);
      await t.ensureVisible(find.text('Agree to stop'));
      await t.pumpAndSettle();
      await t.tap(find.text('Agree to stop'));
      await t.pumpAndSettle();
      expect(
        find.text('The plan will say Stopped and the patient will be told.'),
        findsOneWidget,
      );
      await t.tap(find.widgetWithText(FilledButton, 'Agree to stop'));
      await t.pumpAndSettle();
      expect(repo.responses.single, (5, 'agree_stop', null));
      expect(find.text('Response sent.'), findsOneWidget);
    });

    testWidgets('a clinician can respond but not agree to stop', (t) async {
      await pumpDashboard(t, roles: ['clinician'], declines: [atorvaDecline]);
      await openRDoe(t);
      expect(find.text('Ask to keep taking'), findsOneWidget);
      expect(find.text('Mark as contacted'), findsOneWidget);
      expect(find.text('Agree to stop'), findsNothing);
    });
  });

  testWidgets('V verifies from the keyboard', (t) async {
    final repo = await pumpDashboard(t);
    await openRDoe(t);
    await t.sendKeyEvent(LogicalKeyboardKey.keyV);
    await t.pumpAndSettle();
    expect(repo.planStatus, PlanStatus.verified);
  });

  testWidgets('a clinician can read but not verify or edit', (t) async {
    final repo = await pumpDashboard(t, roles: const ['clinician']);
    await openRDoe(t);
    expect(find.widgetWithText(FilledButton, 'Verify'), findsNothing);
    expect(find.byTooltip('Edit item'), findsNothing);
    expect(
      find.text('Only a pharmacist can verify or edit the plan.'),
      findsOneWidget,
    );
    await t.sendKeyEvent(LogicalKeyboardKey.keyV);
    await t.pumpAndSettle();
    expect(repo.planStatus, PlanStatus.unverified);
  });

  testWidgets('editing an item refuses an unreadable strength, then saves', (
    t,
  ) async {
    final repo = await pumpDashboard(t);
    await openRDoe(t);
    await t.tap(find.byTooltip('Edit item').at(2)); // metoprolol
    await t.pumpAndSettle();
    final strength = find.widgetWithText(TextField, 'Strength');
    await t.enterText(strength, 'lots');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Write a strength like 25 mg or 0.5 mg.'), findsOneWidget);
    expect(repo.edits, isEmpty);
    await t.enterText(strength, '50 mg');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(repo.edits.single.$1, 3);
    expect(repo.edits.single.$2.strength, '50 mg');
    expect(repo.edits.single.$2.scd, isNull);
  });

  testWidgets('flagged scans: 3 red + 1 amber, red first; mark one reviewed', (
    t,
  ) async {
    final repo = await pumpDashboard(t);
    await t.tap(find.text('Flagged scans'));
    await t.pumpAndSettle();
    expect(find.text('Mark reviewed'), findsNWidgets(4));
    await t.tap(find.text('Mark reviewed').first);
    await t.pumpAndSettle();
    await t.enterText(
      find.byType(TextField),
      'Called patient; bottle discarded.',
    );
    await t.tap(find.widgetWithText(FilledButton, 'Mark reviewed'));
    await t.pumpAndSettle();
    expect(repo.resolved, {101: 'Called patient; bottle discarded.'});
    expect(find.text('Mark reviewed'), findsNWidgets(3));
  });

  testWidgets('answering a question; cancelling saves nothing', (t) async {
    final repo = await pumpDashboard(t);
    await t.tap(find.text('Questions'));
    await t.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Answer'), findsNWidgets(4));

    await t.tap(find.widgetWithText(FilledButton, 'Answer').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(repo.questions.every((q) => q.answer == null), isTrue);

    await t.tap(find.widgetWithText(FilledButton, 'Answer').first);
    await t.pumpAndSettle();
    await t.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Answer'),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Write something first.'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Bring it to your visit.');
    await t.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Answer'),
      ),
    );
    await t.pumpAndSettle();
    expect(repo.questions.first.answer, 'Bring it to your visit.');
    expect(find.widgetWithText(FilledButton, 'Answer'), findsNWidgets(3));
  });

  testWidgets(
    'patients and caregivers are told the dashboard is not for them',
    (t) async {
      await pumpDashboard(t, roles: const ['patient']);
      expect(
        find.textContaining('This dashboard is for pharmacists'),
        findsOneWidget,
      );
      expect(find.byType(NavigationRail), findsNothing);
    },
  );

  testWidgets('a failed load shows the error and Try again, not a blank page', (
    t,
  ) async {
    final repo = await pumpDashboard(t, failMe: true);
    expect(find.textContaining("Couldn't load this"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('MedBridge for care teams'), findsOneWidget);
    repo.failMe = false;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('R. Doe'), findsOneWidget);
  });

  testWidgets('idle timeout signs out', (t) async {
    final repo = FakeDashboardRepository();
    final container = ProviderContainer.test(
      overrides: [
        repositoryProvider.overrideWithValue(repo),
        idleTimeoutProvider.overrideWithValue(const Duration(minutes: 15)),
      ],
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: IdleTimeout(child: SizedBox.expand()),
        ),
      ),
    );
    await t.pump(const Duration(minutes: 14));
    await t.tapAt(const Offset(10, 10)); // activity resets the timer
    await t.pump(const Duration(minutes: 14));
    expect(repo.isSignedIn, isTrue);
    await t.pump(const Duration(minutes: 2));
    expect(repo.isSignedIn, isFalse);
    expect(container.read(idleSignOutProvider), isTrue);
  });
}
