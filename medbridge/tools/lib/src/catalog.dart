import 'package:meta/meta.dart';

/// One synthetic catalog product: a common discharge medicine as it is
/// printed on an AVS and a pharmacy label.
///
/// Strengths are marketed product strengths, copied as data. Nothing here is
/// calculated: B9 never computes a dose.
@immutable
final class CatalogDrug {
  /// Creates a product.
  const CatalogDrug(
    this.ing,
    this.printed,
    this.strengths, {
    this.unit = 'mg',
    this.form = 'tablet',
    this.brand,
    this.sigs = const ['Take 1 tab PO daily'],
    this.salt,
  });

  /// Ingredient: an `IN` name in the shipped lexicon.
  final String ing;

  /// Name as printed, e.g. `metoprolol succinate ER`.
  final String printed;

  /// Marketed strengths, as printed (`'3.125'`, `'50'`).
  final List<String> strengths;

  /// Strength unit as printed on an AVS (`mg`, `mcg`, `mEq`).
  final String unit;

  /// `tablet` or `capsule`.
  final String form;

  /// Brand for the optional "Commonly known as:" line.
  final String? brand;

  /// AVS directions this product is commonly written with.
  final List<String> sigs;

  /// Salt printed after the name on pharmacy labels (`potassium`, `HCl`).
  final String? salt;

  /// Name as printed on a pharmacy label: with the salt, when there is one.
  String get labelName => salt == null ? printed : '$ing $salt';

  /// `"<printed> <strength> <unit>"` for strength index [i].
  String strengthText(int i) => '${strengths[i]} $unit';
}

const _daily = ['Take 1 tab PO daily', 'Take 1 tablet by mouth once daily'];
const _bid = ['Take 1 tab PO BID', 'Take 1 tablet by mouth twice daily'];
const _qhs = ['Take 1 tab PO QHS', 'Take 1 tablet by mouth at bedtime'];
const _capDaily = ['Take 1 cap PO daily', 'Take 1 capsule by mouth daily'];

/// The synthetic catalog. Every [CatalogDrug.ing] must resolve in the
/// shipped lexicon (checked by `catalog_test.dart`).
const List<CatalogDrug> catalog = [
  // RAAS
  CatalogDrug(
    'lisinopril',
    'lisinopril',
    ['5', '10', '20', '40'],
    brand: 'Zestril',
    sigs: _daily,
  ),
  CatalogDrug('benazepril', 'benazepril', ['10', '20', '40'], sigs: _daily),
  CatalogDrug(
    'enalapril',
    'enalapril',
    ['5', '10', '20'],
    sigs: [..._daily, ..._bid],
  ),
  CatalogDrug(
    'losartan',
    'losartan',
    ['25', '50', '100'],
    brand: 'Cozaar',
    sigs: _daily,
  ),
  CatalogDrug('valsartan', 'valsartan', ['80', '160', '320'], sigs: _daily),
  // Beta blockers
  CatalogDrug('metoprolol', 'metoprolol succinate ER', [
    '25',
    '50',
    '100',
  ], sigs: _daily),
  CatalogDrug('metoprolol', 'metoprolol tartrate', ['25', '50'], sigs: _bid),
  CatalogDrug('carvedilol', 'carvedilol', [
    '3.125',
    '6.25',
    '12.5',
    '25',
  ], sigs: _bid),
  CatalogDrug('atenolol', 'atenolol', ['25', '50'], sigs: _daily),
  // Statins
  CatalogDrug(
    'atorvastatin',
    'atorvastatin',
    ['10', '20', '40', '80'],
    brand: 'Lipitor',
    sigs: [..._daily, ..._qhs],
  ),
  CatalogDrug(
    'simvastatin',
    'simvastatin',
    ['10', '20', '40'],
    brand: 'Zocor',
    sigs: _qhs,
  ),
  CatalogDrug(
    'rosuvastatin',
    'rosuvastatin',
    ['5', '10', '20'],
    sigs: _daily,
    salt: 'calcium',
  ),
  CatalogDrug('pravastatin', 'pravastatin', ['20', '40'], sigs: _qhs),
  // Other cardiovascular
  CatalogDrug(
    'amlodipine',
    'amlodipine',
    ['2.5', '5', '10'],
    brand: 'Norvasc',
    sigs: _daily,
  ),
  CatalogDrug('nifedipine', 'nifedipine ER', ['30', '60'], sigs: _daily),
  CatalogDrug('hydrochlorothiazide', 'hydrochlorothiazide', [
    '12.5',
    '25',
  ], sigs: _daily),
  CatalogDrug('chlorthalidone', 'chlorthalidone', ['25'], sigs: _daily),
  CatalogDrug(
    'furosemide',
    'furosemide',
    ['20', '40'],
    brand: 'Lasix',
    sigs: [..._daily, ..._bid],
  ),
  CatalogDrug('spironolactone', 'spironolactone', ['25', '50'], sigs: _daily),
  CatalogDrug(
    'hydralazine',
    'hydralazine',
    ['25', '50'],
    sigs: ['Take 1 tab PO TID'],
  ),
  CatalogDrug('clonidine', 'clonidine', ['0.1', '0.2'], sigs: _bid),
  CatalogDrug(
    'warfarin',
    'warfarin',
    ['1', '2', '5'],
    brand: 'Coumadin',
    sigs: ['Take 1 tab PO daily in the evening'],
  ),
  CatalogDrug(
    'apixaban',
    'apixaban',
    ['2.5', '5'],
    brand: 'Eliquis',
    sigs: _bid,
  ),
  CatalogDrug(
    'clopidogrel',
    'clopidogrel',
    ['75'],
    brand: 'Plavix',
    sigs: _daily,
  ),
  // Diabetes
  CatalogDrug(
    'metformin',
    'metformin',
    ['500', '850', '1000'],
    brand: 'Glucophage',
    sigs: _bid,
  ),
  CatalogDrug(
    'glipizide',
    'glipizide',
    ['5', '10'],
    sigs: ['Take 1 tab PO daily with breakfast'],
  ),
  CatalogDrug('glyburide', 'glyburide', ['2.5', '5'], sigs: _daily),
  // GI
  CatalogDrug(
    'omeprazole',
    'omeprazole',
    ['20', '40'],
    form: 'capsule',
    sigs: _capDaily,
  ),
  CatalogDrug(
    'pantoprazole',
    'pantoprazole',
    ['20', '40'],
    sigs: _daily,
    salt: 'sodium',
  ),
  // Other
  CatalogDrug(
    'levothyroxine',
    'levothyroxine',
    ['25', '50', '75', '100'],
    unit: 'mcg',
    brand: 'Synthroid',
    sigs: ['Take 1 tab PO daily before breakfast'],
  ),
  CatalogDrug(
    'sertraline',
    'sertraline',
    ['25', '50', '100'],
    sigs: _daily,
    salt: 'HCl',
  ),
  CatalogDrug('trazodone', 'trazodone', ['50', '100'], sigs: _qhs, salt: 'HCl'),
  CatalogDrug(
    'gabapentin',
    'gabapentin',
    ['100', '300'],
    form: 'capsule',
    sigs: ['Take 1 cap PO TID'],
  ),
  CatalogDrug(
    'tamsulosin',
    'tamsulosin',
    ['0.4'],
    form: 'capsule',
    sigs: ['Take 1 cap PO QHS'],
  ),
  CatalogDrug('allopurinol', 'allopurinol', ['100', '300'], sigs: _daily),
  CatalogDrug('donepezil', 'donepezil', ['5', '10'], sigs: _qhs, salt: 'HCl'),
  CatalogDrug(
    'hydroxyzine',
    'hydroxyzine',
    ['25'],
    sigs: ['Take 1 tab PO TID'],
  ),
  CatalogDrug(
    'potassium chloride',
    'potassium chloride ER',
    ['10', '20'],
    unit: 'mEq',
    sigs: _daily,
  ),
  CatalogDrug(
    'prednisone',
    'prednisone',
    ['10', '20'],
    sigs: [
      'Take 1 tab PO daily',
      'Take 4 tabs daily x 3 days then 2 tabs daily',
    ],
  ),
  // Antibiotics (short courses; amoxicillin exercises the penicillin allergy)
  CatalogDrug(
    'amoxicillin',
    'amoxicillin',
    ['500'],
    form: 'capsule',
    sigs: ['Take 1 cap PO TID'],
  ),
  CatalogDrug(
    'cephalexin',
    'cephalexin',
    ['500'],
    form: 'capsule',
    sigs: ['Take 1 cap PO QID'],
  ),
  CatalogDrug(
    'metronidazole',
    'metronidazole',
    ['500'],
    sigs: ['Take 1 tab PO BID'],
  ),
];
