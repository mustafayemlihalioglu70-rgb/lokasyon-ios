import 'package:flutter_test/flutter_test.dart';
import 'package:lokasyon/features/auth/domain/validators/username_validator.dart';

void main() {
  group('UsernameValidator Unit Tests', () {
    test('Empty or null username should return error', () {
      expect(UsernameValidator.validate(null), 'Lütfen bir kullanıcı adı girin');
      expect(UsernameValidator.validate(''), 'Lütfen bir kullanıcı adı girin');
      expect(UsernameValidator.validate('   '), 'Lütfen bir kullanıcı adı girin');
    });

    test('Username too short should return error', () {
      expect(UsernameValidator.validate('ab'), 'Kullanıcı adı 3-20 karakter uzunluğunda olmalıdır');
      expect(UsernameValidator.validate('a'), 'Kullanıcı adı 3-20 karakter uzunluğunda olmalıdır');
    });

    test('Username too long should return error', () {
      expect(UsernameValidator.validate('a' * 21), 'Kullanıcı adı 3-20 karakter uzunluğunda olmalıdır');
    });

    test('Username with invalid characters should return error', () {
      expect(UsernameValidator.validate('user-name'), 'Kullanıcı adı sadece küçük harf, rakam ve alt çizgi (_) içerebilir');
      expect(UsernameValidator.validate('user name'), 'Kullanıcı adı sadece küçük harf, rakam ve alt çizgi (_) içerebilir');
      expect(UsernameValidator.validate('USER123'), 'Kullanıcı adı sadece küçük harf, rakam ve alt çizgi (_) içerebilir');
      expect(UsernameValidator.validate('user@123'), 'Kullanıcı adı sadece küçük harf, rakam ve alt çizgi (_) içerebilir');
    });

    test('Valid username should return null', () {
      expect(UsernameValidator.validate('user_123'), isNull);
      expect(UsernameValidator.validate('mustafa'), isNull);
      expect(UsernameValidator.validate('lokasyon_app'), isNull);
    });
  });
}
