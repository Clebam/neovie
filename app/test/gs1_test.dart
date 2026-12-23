import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/domain/gs1.dart';

import 'bdpm.dart';

void main() {
  // A real French box code from the BDPM (public data), with a valid key.
  const cip = '3400935875723';
  const gs = '\u001d';

  test('CIP13 key and prefix', () {
    expect(validCip13(cip), isTrue);
    expect(validCip13('3400935875724'), isFalse);
    expect(validCip13('4006381333931'), isFalse, reason: 'not a French box');
  });

  test('GS1 DataMatrix: GTIN, expiry, batch, serial ignored', () {
    final code = parseBoxCode(
      ']d2010$cip${'17'}280531${'10'}AB12C$gs${'21'}XYZ987',
    )!;
    expect(code.cip13, cip);
    expect(code.expiry, DateTime(2028, 5, 31));
    expect(code.batch, 'AB12C');
  });

  test('serial before expiry and batch, separators written out', () {
    final code = parseBoxCode('010${cip}21SERIAL1<GS>17270400<GS>10L-42')!;
    expect(code.cip13, cip);
    expect(code.expiry, DateTime(2027, 4, 30), reason: 'day 00 = end of month');
    expect(code.batch, 'L-42');
  });

  test('a plain 13-digit code is read as a CIP13', () {
    expect(parseBoxCode(cip)?.cip13, cip);
    expect(parseBoxCode('3400935875724'), isNull);
  });

  test('nonsense or a broken GTIN gives nothing', () {
    expect(parseBoxCode(''), isNull);
    expect(parseBoxCode('hello'), isNull);
    expect(parseBoxCode('01123'), isNull);
    expect(parseBoxCode('0104006381333931'), isNull);
    expect(parseBoxCode('010${cip}17281399')?.expiry, isNull);
  });

  test('the catalog finds the box by its exact code only', () {
    final box = bdpm.byCip(cip)!;
    expect(box.drug.name, 'Prograf');
    expect(box.variant.strength, '5 mg');
    expect(box.variant.form, 'gélule');
    expect(box.units, 50);
    expect(bdpm.byCip('3400935875724'), isNull);
  });
}
