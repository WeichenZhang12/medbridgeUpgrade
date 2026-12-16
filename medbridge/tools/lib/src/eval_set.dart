import 'package:med_core/med_core.dart';
import 'package:meta/meta.dart';

/// Format tag of an eval set file. Real-photo OCR exports use the same shape.
const String evalSetFormat = 'medbridge-eval/1';

/// A set of labelled cases: OCR output plus the truth for each.
@immutable
final class EvalSet {
  /// Creates a set.
  const EvalSet({required this.source, required this.cases});

  /// Decodes a set; throws [FormatException] on a wrong format tag.
  factory EvalSet.fromJson(Map<String, Object?> j) {
    if (j['format'] != evalSetFormat) {
      throw FormatException('Not a $evalSetFormat file: ${j['format']}');
    }
    return EvalSet(
      source: j['source']! as String,
      cases: [for (final c in _maps(j['cases'])) EvalCase.fromJson(c)],
    );
  }

  /// Where the set came from, e.g. `synth_avs seed=20261216`.
  final String source;

  /// The cases.
  final List<EvalCase> cases;

  /// JSON form.
  Map<String, Object?> toJson() => {
    'format': evalSetFormat,
    'source': source,
    'cases': [for (final c in cases) c.toJson()],
  };
}

/// One patient: an AVS read and the bottles scanned against its plan.
@immutable
final class EvalCase {
  /// Creates a case.
  const EvalCase({
    required this.id,
    required this.level,
    required this.avs,
    required this.items,
    required this.allergies,
    required this.bottles,
  });

  /// Decodes a case.
  factory EvalCase.fromJson(Map<String, Object?> j) => EvalCase(
    id: j['id']! as String,
    level: (j['level'] as String?) ?? 'real',
    avs: [for (final l in _maps(j['avs'])) AvsLine.fromJson(l)],
    items: [for (final i in _maps(j['items'])) TruthItem.fromJson(i)],
    allergies: _strings(j['allergies']),
    bottles: [for (final b in _maps(j['bottles'])) BottleCase.fromJson(b)],
  );

  /// Case id.
  final String id;

  /// Noise level name (`clean` … `heavy`), or `real` for photo exports.
  final String level;

  /// AVS OCR lines in reading order. Empty when only bottles were labelled.
  final List<AvsLine> avs;

  /// The true plan: what the AVS says.
  final List<TruthItem> items;

  /// True allergy terms, lower case (class group keys included).
  final List<String> allergies;

  /// Bottles scanned against this plan.
  final List<BottleCase> bottles;

  /// JSON form.
  Map<String, Object?> toJson() => {
    'id': id,
    'level': level,
    'avs': [for (final l in avs) l.toJson()],
    'items': [for (final i in items) i.toJson()],
    'allergies': allergies,
    'bottles': [for (final b in bottles) b.toJson()],
  };
}

/// One OCR line of an AVS page.
@immutable
final class AvsLine {
  /// Creates a line.
  const AvsLine(this.text, {this.top = 0, this.page = 0});

  /// Decodes a line.
  factory AvsLine.fromJson(Map<String, Object?> j) => AvsLine(
    j['text']! as String,
    top: (j['top'] as num?)?.toDouble() ?? 0,
    page: (j['page'] as num?)?.toInt() ?? 0,
  );

  /// Recognized text.
  final String text;

  /// Top edge in page pixels.
  final double top;

  /// Zero-based page.
  final int page;

  /// As a core [OcrLine].
  OcrLine toOcr() => OcrLine(text, box: OcrBox(0, top, 0, 0), page: page);

  /// JSON form.
  Map<String, Object?> toJson() => {'text': text, 'top': top, 'page': page};
}

/// One true plan item.
@immutable
final class TruthItem {
  /// Creates an item.
  const TruthItem({
    required this.action,
    required this.ings,
    required this.drugLine,
    required this.sig,
    this.holdNote,
    this.line,
  });

  /// Decodes an item.
  factory TruthItem.fromJson(Map<String, Object?> j) => TruthItem(
    action: PlanAction.values.byName(j['action']! as String),
    ings: _strings(j['ings']).toSet(),
    drugLine: j['drugLine']! as String,
    sig: (j['sig'] as String?) ?? '',
    holdNote: j['holdNote'] as String?,
    line: (j['line'] as num?)?.toInt(),
  );

  /// What the AVS says to do.
  final PlanAction action;

  /// Ingredients (lexicon `IN` names).
  final Set<String> ings;

  /// Clean drug line, e.g. `losartan 50 mg tablet`.
  final String drugLine;

  /// Clean directions (empty for most stopped items).
  final String sig;

  /// Hold condition, for held items.
  final String? holdNote;

  /// Index of the drug line in [EvalCase.avs], when known.
  final int? line;

  /// Strength parsed from the clean drug line.
  Strength? get strength => Strength.tryParse(drugLine);

  /// JSON form.
  Map<String, Object?> toJson() => {
    'action': action.name,
    'ings': ings.toList()..sort(),
    'drugLine': drugLine,
    'sig': sig,
    'holdNote': ?holdNote,
    'line': ?line,
  };
}

/// One bottle: the camera frames and the true result.
@immutable
final class BottleCase {
  /// Creates a bottle.
  const BottleCase({
    required this.id,
    required this.kind,
    required this.frames,
    required this.truth,
  });

  /// Decodes a bottle.
  factory BottleCase.fromJson(Map<String, Object?> j) => BottleCase(
    id: j['id']! as String,
    kind: (j['kind'] as String?) ?? 'real',
    frames: [for (final f in j['frames']! as List) _strings(f)],
    truth: BottleTruth.fromJson((j['truth']! as Map).cast<String, Object?>()),
  );

  /// Bottle id.
  final String id;

  /// Scenario, e.g. `on_plan`, `old_strength`, `duplicate`.
  final String kind;

  /// OCR lines per camera frame.
  final List<List<String>> frames;

  /// What the bottle really is and what result it should get.
  final BottleTruth truth;

  /// As core [OcrFrame]s, 100 ms apart.
  List<OcrFrame> toOcr() => [
    for (var i = 0; i < frames.length; i++)
      OcrFrame([for (final t in frames[i]) OcrLine(t)], tMs: i * 100),
  ];

  /// JSON form.
  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind,
    'frames': frames,
    'truth': truth.toJson(),
  };
}

/// The true identity of a bottle and its expected result.
@immutable
final class BottleTruth {
  /// Creates a truth record.
  const BottleTruth({
    required this.ings,
    required this.strength,
    required this.status,
    required this.reason,
    required this.sev,
  });

  /// Decodes a truth record.
  factory BottleTruth.fromJson(Map<String, Object?> j) => BottleTruth(
    ings: _strings(j['ings']).toSet(),
    strength: j['strength'] as String?,
    status: ReconStatus.values.byName(j['status']! as String),
    reason: j['reason']! as String,
    sev: Severity.values.byName(j['sev']! as String),
  );

  /// Ingredients.
  final Set<String> ings;

  /// Strength as printed, e.g. `50 mg`.
  final String? strength;

  /// Expected status.
  final ReconStatus status;

  /// Expected reason code.
  final String reason;

  /// Expected severity (after safety overlays).
  final Severity sev;

  /// [strength] parsed.
  Strength? get parsedStrength =>
      strength == null ? null : Strength.tryParse(strength!);

  /// JSON form.
  Map<String, Object?> toJson() => {
    'ings': ings.toList()..sort(),
    'strength': strength,
    'status': status.name,
    'reason': reason,
    'sev': sev.name,
  };
}

List<Map<String, Object?>> _maps(Object? v) => [
  if (v is List)
    for (final e in v) (e! as Map).cast<String, Object?>(),
];

List<String> _strings(Object? v) => [
  if (v is List)
    for (final e in v) e! as String,
];
