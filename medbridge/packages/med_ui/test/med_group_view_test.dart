import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_core/med_core.dart';
import 'package:med_ui/med_ui.dart';

void main() {
  for (final locale in MedL10n.supportedLocales) {
    test('F13: every group has its own label in ${locale.languageCode}', () {
      final l = lookupMedL10n(locale);
      final labels = [for (final g in MedGroup.values) g.label(l)];
      expect(labels, everyElement(isNotEmpty));
      expect(labels.toSet(), hasLength(MedGroup.values.length));
    });
  }

  test('F13: every group has a glyph', () {
    expect([for (final g in MedGroup.values) g.icon], everyElement(isA<IconData>()));
  });
}
