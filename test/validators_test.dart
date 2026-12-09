import 'package:amol_strelema_flutter/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('validates citizen name', () {
      expect(Validators.citizenName(''), isNotNull);
      expect(Validators.citizenName('A'), isNotNull);
      expect(Validators.citizenName('Ramesh 123'), isNotNull);
      expect(Validators.citizenName('Suresh Deshmukh'), isNull);
    });

    test('validates 10-digit Indian mobile number', () {
      expect(Validators.mobileNumber(''), isNotNull);
      expect(Validators.mobileNumber('98765'), isNotNull);
      expect(Validators.mobileNumber('5123456789'), isNotNull);
      expect(Validators.mobileNumber('9876543210'), isNull);
    });

    test('validates grievance notes', () {
      expect(Validators.notes(''), isNotNull);
      expect(Validators.notes('Short'), isNotNull);
      expect(Validators.notes('Water supply issue near Shivajinagar.'), isNull);
    });
  });
}
