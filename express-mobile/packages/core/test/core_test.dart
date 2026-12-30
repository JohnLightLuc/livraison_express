import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('displayCiPhone retire l’indicatif ivoirien', () {
    expect(displayCiPhone('+2250708091011'), '07 08 09 10 11');
    expect(displayCiPhone('0708091011'), '07 08 09 10 11');
    expect(displayCiPhone('00225 07-08-09-10-11'), '07 08 09 10 11');
    expect(displayCiPhone('1315'), '1315');
    expect(displayCiPhone('+33612345678'), '+33612345678');
    // Étranger composé avec 00 : 10 chiffres après 00, mais pas ivoirien.
    expect(displayCiPhone('0049 30 123456'), '0049 30 123456');
  });

  group('formatCiPhone', () {
    test('formate par paires et ignore les chiffres en trop', () {
      expect(formatCiPhone('0708091011'), '07 08 09 10 11');
      expect(formatCiPhone('07 08 09 10 11 99'), '07 08 09 10 11');
      expect(formatCiPhone('0708'), '07 08');
      expect(formatCiPhone(''), '');
    });
    test('isValidCiPhone exige 10 chiffres', () {
      expect(isValidCiPhone('07 08 09 10 11'), isTrue);
      expect(isValidCiPhone('07 08 09'), isFalse);
    });
  });

  group('formatFcfa', () {
    test('sépare les milliers par une espace insécable', () {
      expect(formatFcfa(1350), '1 350');
      expect(formatFcfa(120), '120');
      expect(formatFcfa(1250000), '1 250 000');
    });
  });

  group('AccountStatus', () {
    test('fromCode renvoie null pour un code inconnu', () {
      expect(AccountStatus.fromCode('pending'), AccountStatus.pending);
      expect(AccountStatus.fromCode('autre'), isNull);
      expect(AccountStatus.fromCode(null), isNull);
    });
  });

  group('Result', () {
    test('Success et ErrorResult sont comparables par valeur', () {
      expect(const Success<int>(1), const Success<int>(1));
      expect(
        const ErrorResult<int>(NetworkFailure()),
        const ErrorResult<int>(NetworkFailure()),
      );
    });
  });
}
