import 'package:flutter_test/flutter_test.dart';
import 'package:med_core/med_core.dart' as core;
import 'package:medbridge/features/my_meds/med_groups.dart';
import 'package:medbridge_client/medbridge_client.dart';

PlanItemRow _row(String name, {String classIdsJson = '[]'}) => PlanItemRow(
  planId: 1,
  itemKey: name,
  action: 'keep',
  name: name,
  ingsJson: '["$name"]',
  strength: '10 mg',
  form: 'tablet',
  sigRaw: '',
  src: name,
  conf: 0.95,
  classIdsJson: classIdsJson,
);

void main() {
  group('F13 groupOfItem', () {
    test('uses the classes stored on the plan row', () {
      expect(
        groupOfItem(_row('atorvastatin', classIdsJson: '["C10AA"]'), null),
        core.MedGroup.cholesterol,
      );
    });

    test('falls back to the lexicon for a row saved without classes', () {
      final lexicon = {
        'warfarin': {'B01AA'},
      };
      expect(groupOfItem(_row('warfarin'), lexicon), core.MedGroup.bloodThinner);
    });

    test('nothing known: other', () {
      expect(groupOfItem(_row('warfarin'), null), core.MedGroup.other);
      expect(groupOfItem(_row('mystery'), const {}), core.MedGroup.other);
    });
  });

  test('F13 groupPlanItems: red first, groups in display order', () {
    final items = [
      _row('atorvastatin', classIdsJson: '["C10AA"]'),
      _row('lisinopril', classIdsJson: '["C09AA"]'),
      _row('losartan', classIdsJson: '["C09CA"]'),
    ];
    final layout = groupPlanItems(
      items,
      isRed: (r) => r.name == 'lisinopril',
      groupOf: (r) => groupOfItem(r, null),
    );
    expect(layout.attention.map((r) => r.name), ['lisinopril']);
    expect(layout.groups.map((g) => g.$1), [
      core.MedGroup.bloodPressure,
      core.MedGroup.cholesterol,
    ]);
    expect(layout.groups.first.$2.map((r) => r.name), ['losartan']);
  });
}
