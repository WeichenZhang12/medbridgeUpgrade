import 'label_ocr.dart';

/// Not in the browser: the phone apps use the native camera pipeline
/// instead, so photo reading is not offered here.
LabelOcr createLabelOcr() => const _NoOcr();

class _NoOcr implements LabelOcr {
  const _NoOcr();
  @override
  bool get available => false;
  @override
  Future<OcrOutcome> pickAndRead() async => const OcrFailed();
}
