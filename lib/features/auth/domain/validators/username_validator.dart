class UsernameValidator {
  UsernameValidator._();

  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Lütfen bir kullanıcı adı girin';
    }
    final clean = value.trim();
    if (clean.length < 3 || clean.length > 20) {
      return 'Kullanıcı adı 3-20 karakter uzunluğunda olmalıdır';
    }
    if (!RegExp(r'^[a-z0-9_]+$').hasMatch(clean)) {
      return 'Kullanıcı adı sadece küçük harf, rakam ve alt çizgi (_) içerebilir';
    }
    return null;
  }
}
