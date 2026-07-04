abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Sunucu hatası oluştu.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Önbellek hatası oluştu.']);
}

sealed class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class InvalidCredentials extends AuthFailure {
  const InvalidCredentials([super.message = 'Geçersiz e-posta veya şifre.']);
}

class NetworkFailure extends AuthFailure {
  const NetworkFailure([super.message = 'İnternet bağlantısı yok. Lütfen bağlantınızı kontrol edin.']);
}

class UserCancelled extends AuthFailure {
  const UserCancelled([super.message = 'Giriş işlemi iptal edildi.']);
}

class TooManyRequests extends AuthFailure {
  const TooManyRequests([super.message = 'Çok fazla deneme yapıldı. Lütfen daha sonra tekrar deneyin.']);
}

class UsernameAlreadyExists extends AuthFailure {
  const UsernameAlreadyExists([super.message = 'Bu kullanıcı adı başka bir üye tarafından alınmış.']);
}

class UnknownFailure extends AuthFailure {
  const UnknownFailure([super.message = 'Bilinmeyen bir hata oluştu.']);
}

sealed class ProfileFailure extends Failure {
  const ProfileFailure(super.message);
}

class ProfileUpdateFailure extends ProfileFailure {
  const ProfileUpdateFailure([super.message = 'Profil güncellenemedi.']);
}

class AvatarUploadFailure extends ProfileFailure {
  const AvatarUploadFailure([super.message = 'Profil resmi yüklenemedi.']);
}

class FollowFailure extends ProfileFailure {
  const FollowFailure([super.message = 'Takip işlemi başarısız.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
