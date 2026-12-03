import 'package:flutter_test/flutter_test.dart';
import 'package:lumiserve/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty and badly formatted emails', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('nica'), isNotNull);
      expect(Validators.email('nica@'), isNotNull);
      expect(Validators.email('nica@mail'), isNotNull);
    });

    test('accepts a valid email', () {
      expect(Validators.email('nica@siswa.unimas.my'), isNull);
      expect(Validators.email('  test.user+lab@gmail.com  '), isNull);
    });
  });

  group('Validators.password', () {
    test('enforces length, letters and numbers', () {
      expect(Validators.password(''), 'Password is required');
      expect(Validators.password('ab12'), contains('8 characters'));
      expect(Validators.password('12345678'), contains('letter'));
      expect(Validators.password('abcdefgh'), contains('number'));
      expect(Validators.password('lumiServe7'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('requires a matching value', () {
      expect(Validators.confirmPassword('', 'abc12345'), isNotNull);
      expect(
        Validators.confirmPassword('abc12346', 'abc12345'),
        'Passwords do not match',
      );
      expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
    });
  });

  group('Validators.requiredText', () {
    test('checks required, min and max length', () {
      expect(Validators.requiredText('  ', 'Title'), 'Title is required');
      expect(Validators.requiredText('ab', 'Title', min: 3), isNotNull);
      expect(Validators.requiredText('a' * 61, 'Title', max: 60), isNotNull);
      expect(Validators.requiredText('Tutoring', 'Title', min: 3), isNull);
    });
  });
}
