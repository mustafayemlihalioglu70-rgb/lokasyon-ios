# Lokasyon Engineering Handbook
## 00_MASTER_ARCHITECTURE.md (Part 2)

# Feature-First Architecture

```text
lib/
 ├── app/
 ├── core/
 ├── shared/
 ├── features/
 │    ├── auth/
 │    ├── discover/
 │    ├── social_feed/
 │    ├── memories/
 │    ├── events/
 │    ├── business/
 │    ├── profile/
 │    ├── notifications/
 │    └── settings/
 └── main.dart
```

Her feature aşağıdaki yapıyı kullanacaktır:

```text
feature/
 ├── application/
 ├── data/
 │    ├── datasources/
 │    ├── dto/
 │    └── repositories/
 ├── domain/
 │    ├── entities/
 │    ├── repositories/
 │    └── usecases/
 ├── presentation/
 │    ├── screens/
 │    ├── widgets/
 │    ├── providers/
 │    └── controllers/
 └── services/
```

---

# Katman Kuralları

## Presentation

- Firebase import edemez.
- Firestore import edemez.
- Sadece Riverpod Notifier kullanır.
- İş mantığı içermez.

## Application

- Kullanıcı aksiyonlarını yönetir.
- UseCase'leri tetikler.
- UI ile Domain arasında köprü görevi görür.

## Domain

- Flutter bağımsızdır.
- Firebase bağımsızdır.
- Sadece iş kuralları bulunur.
- Entity'ler immutable olacaktır.

## Data

- Firebase erişimi burada yapılır.
- DTO dönüşümleri burada yapılır.
- Repository implementasyonları burada bulunur.

---

# Veri Akışı

```text
UI

↓

Riverpod Notifier

↓

Use Case

↓

Repository Interface

↓

Repository Implementation

↓

Datasource

↓

Firebase

↓

Firestore
```

Ters yönde aynı akış kullanılarak UI güncellenir.

---

# Firestore Koleksiyon Tasarımı

```text
users/

posts/

stories/

memories/

events/

businesses/

comments/

likes/

notifications/

reports/
```

Her koleksiyon tek sorumluluk ilkesine uygun olacaktır.

---

# Repository Standartları

Her feature kendi repository arayüzüne sahip olacaktır.

Örnek:

MemoryRepository

EventRepository

BusinessRepository

PostRepository

UserRepository

Repository'ler birbirlerini çağırmayacaktır.

---

# Servis Katmanı

Servisler iş mantığı değil, platform entegrasyonlarını yönetir.

Standart servisler:

LocationService

PermissionService

StorageService

NotificationService

CameraService

WeatherService

AnalyticsService

---

# Living City Engine Mimarisi

Katman sırası:

```text
Google Map

↓

Weather Layer

↓

Day/Night Layer

↓

Season Layer

↓

Heat Layer

↓

Business Pins

↓

Event Pins

↓

Memory Pins

↓

User Location

↓

Bottom Sheets

↓

Floating Actions
```

Living City Engine yalnızca görsel katmandır.

Harita verisini değiştirmez.

---

# Performans Kuralları

- Lazy loading kullanılacaktır.
- Marker clustering zorunludur.
- Görseller cache'lenmelidir.
- Firestore sorguları indeksli olacaktır.
- Görünmeyen marker'lar yüklenmeyecektir.
- Her ekran 60 FPS hedefler.

---

# Sprint 0 Part 2 Acceptance

- Feature mimarisi tamamlandı.
- Katman kuralları tanımlandı.
- Firestore yapısı belirlendi.
- Veri akışı netleştirildi.
- Living City Engine katmanları tanımlandı.

# Antigravity Notu

Hiçbir implementasyon bu mimariyi ihlal edemez.
Önce bu belgeyi referans al, sonra kod üret.
