import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Security and Validation Tests', () {
    test('validate script injection patterns in input text', () {
      final scriptRegex = RegExp(r'<[^>]*>');
      
      expect(scriptRegex.hasMatch('<script>alert("Hacked!")</script>'), isTrue);
      expect(scriptRegex.hasMatch('<img src=x onerror=alert(1)>'), isTrue);
      expect(scriptRegex.hasMatch('normal text message'), isFalse);
    });

    test('validate displayName field boundaries', () {
      String? validateDisplayName(String? val) {
        if (val == null || val.trim().isEmpty) return 'İsim boş olamaz';
        if (val.trim().length < 2) return 'İsim en az 2 karakter olmalıdır';
        if (val.trim().length > 50) return 'İsim en fazla 50 karakter olmalıdır';
        if (RegExp(r'<[^>]*>').hasMatch(val)) return 'Geçersiz karakterler içeriyor';
        return null;
      }

      expect(validateDisplayName(''), equals('İsim boş olamaz'));
      expect(validateDisplayName('a'), equals('İsim en az 2 karakter olmalıdır'));
      expect(validateDisplayName('a' * 51), equals('İsim en fazla 50 karakter olmalıdır'));
      expect(validateDisplayName('valid name'), isNull);
      expect(validateDisplayName('<script>bad</script>'), equals('Geçersiz karakterler içeriyor'));
    });

    test('validate comment length and injection controls', () {
      String? validateComment(String? val) {
        if (val == null || val.trim().isEmpty) return 'Yorum boş olamaz';
        if (val.trim().length > 200) return 'Yorum en fazla 200 karakter olmalıdır';
        if (RegExp(r'<[^>]*>').hasMatch(val)) return 'Geçersiz karakterler içeriyor';
        return null;
      }

      expect(validateComment(''), equals('Yorum boş olamaz'));
      expect(validateComment('a' * 201), equals('Yorum en fazla 200 karakter olmalıdır'));
      expect(validateComment('valid comment'), isNull);
      expect(validateComment('<b>bold text</b>'), equals('Geçersiz karakterler içeriyor'));
    });
  });
}
