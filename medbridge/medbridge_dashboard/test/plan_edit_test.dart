import 'package:flutter_test/flutter_test.dart';
import 'package:medbridge_dashboard/data/plan_edit.dart';
import 'package:medbridge_dashboard/routing/router.dart';

import 'support/fake_repository.dart';

void main() {
  final metoprolol = B10.items[2]; // change, 25 mg, has an SCD

  group('editedInput', () {
    test('a strength change clears the stale SCD so strength is compared', () {
      final input = editedInput(
        metoprolol,
        const PlanItemEdit(
          action: 'change',
          strength: '50 mg',
          sigRaw: 'Take 1 tab PO daily',
        ),
      );
      expect(input.strength, '50 mg');
      expect(input.scd, isNull);
      expect(input.conf, 1.0);
    });

    test('the medicine identity is never changed by an edit', () {
      final input = editedInput(
        metoprolol,
        const PlanItemEdit(
          action: 'keep',
          strength: '25 mg',
          sigRaw: 'Take 1 tab PO BID',
        ),
      );
      expect(input.name, metoprolol.name);
      expect(input.rxcui, metoprolol.rxcui);
      expect(input.ings, ['metoprolol']);
      expect(input.scd, metoprolol.scd); // strength unchanged → SCD kept
      expect(input.action, 'keep');
      expect(input.sigRaw, 'Take 1 tab PO BID');
    });

    test('an untouched item keeps its original confidence', () {
      final input = editedInput(
        metoprolol,
        PlanItemEdit(
          action: metoprolol.action,
          strength: metoprolol.strength,
          sigRaw: metoprolol.sigRaw,
        ),
      );
      expect(input.conf, metoprolol.conf);
    });

    test('a hold note is kept only for hold items', () {
      const edit = PlanItemEdit(
        action: 'keep',
        strength: '500 mg',
        sigRaw: 'x',
        holdNote: 'follow-up',
      );
      expect(editedInput(B10.items[4], edit).holdNote, isNull);
      const hold = PlanItemEdit(
        action: 'hold',
        strength: '500 mg',
        sigRaw: 'x',
        holdNote: 'follow-up',
      );
      expect(editedInput(B10.items[4], hold).holdNote, 'follow-up');
    });
  });

  group('validateEdit', () {
    test('an unreadable strength is refused', () {
      const edit = PlanItemEdit(action: 'keep', strength: 'lots', sigRaw: '');
      expect(validateEdit(edit), PlanEditProblem.strengthUnreadable);
    });

    test('a readable or empty strength is accepted', () {
      for (final s in ['25 mg', '0.5 mg', '']) {
        expect(
          validateEdit(PlanItemEdit(action: 'keep', strength: s, sigRaw: '')),
          isNull,
          reason: s,
        );
      }
    });
  });

  group('dashboardRedirect', () {
    test('signed out → sign-in, and sign-in itself is allowed (no loop)', () {
      expect(
        dashboardRedirect(signedIn: false, location: '/patients'),
        Routes.signIn,
      );
      expect(
        dashboardRedirect(signedIn: false, location: Routes.signIn),
        isNull,
      );
    });

    test('signed in → leaves sign-in for the patient list', () {
      expect(
        dashboardRedirect(signedIn: true, location: Routes.signIn),
        Routes.patients,
      );
      expect(dashboardRedirect(signedIn: true, location: '/flags'), isNull);
    });
  });
}
