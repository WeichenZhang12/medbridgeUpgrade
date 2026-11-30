import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'label_ocr.dart';

/// Tesseract.js, pinned. Loaded on first use only; its worker, WebAssembly
/// core and English data come from the same CDN. Recognition runs in the
/// page: the photo itself never leaves the browser.
const _tesseractUrl =
    'https://cdn.jsdelivr.net/npm/tesseract.js@5.1.1/dist/tesseract.min.js';

LabelOcr createLabelOcr() => _WebLabelOcr();

class _WebLabelOcr implements LabelOcr {
  Future<void>? _loading;

  @override
  bool get available => true;

  @override
  Future<OcrOutcome> pickAndRead() async {
    // Open the picker first, synchronously inside the tap.
    final file = _pickImage();
    _loading ??= _loadTesseract();
    final picked = await file;
    if (picked == null) return const OcrCancelled();
    try {
      await _loading;
      final tesseract = web.window.getProperty<JSObject>('Tesseract'.toJS);
      final result = await tesseract
          .callMethod<JSPromise<JSObject>>(
            'recognize'.toJS,
            picked,
            'eng'.toJS,
          )
          .toDart;
      final data = result.getProperty<JSObject>('data'.toJS);
      final text = data.getProperty<JSString>('text'.toJS).toDart;
      final lines = labelLines(text);
      return lines.isEmpty ? const OcrFailed() : OcrRead(lines);
    } on Object {
      _loading = null; // let the next tap retry the download
      return const OcrFailed();
    }
  }

  /// A hidden file input; `capture` makes phones open the rear camera.
  Future<web.File?> _pickImage() {
    final done = Completer<web.File?>();
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = 'image/*'
      ..setAttribute('capture', 'environment');
    input
      ..addEventListener(
        'change',
        ((web.Event _) {
          if (!done.isCompleted) done.complete(input.files?.item(0));
        }).toJS,
      )
      ..addEventListener(
        'cancel',
        ((web.Event _) {
          if (!done.isCompleted) done.complete(null);
        }).toJS,
      )
      ..click();
    return done.future;
  }

  Future<void> _loadTesseract() {
    if (web.window.has('Tesseract')) return Future.value();
    final done = Completer<void>();
    final script = web.HTMLScriptElement()
      ..src = _tesseractUrl
      ..crossOrigin = 'anonymous';
    script
      ..addEventListener('load', ((web.Event _) => done.complete()).toJS)
      ..addEventListener(
        'error',
        ((web.Event _) => done.completeError(StateError('OCR load'))).toJS,
      );
    web.document.head!.append(script);
    return done.future;
  }
}
