# Lokasyon Engineering Handbook
## 00_MASTER_ARCHITECTURE.md (Part 1)

# Executive Summary

Lokasyon, gerçek dünyadaki buluşmaları dijital hafızaya dönüştüren konum tabanlı bir sosyal platformdur.

## v1.0 Kapsamı

- Varsayılan açılış ekranı: Keşfet (Harita)
- Google Maps tabanlı keşif
- Kullanıcı anıları (pin)
- Etkinlik pinleri
- İşletme pinleri
- Sponsorlu işletmeler
- Sosyal akış
- Hikâyeler
- Beğeni / yorum sistemi
- İşletme başvuru platformu
- Living City Engine

Yeni özellik eklenmeyecektir.

---

# Ürün Felsefesi

Lokasyon'un amacı yalnızca harita göstermek değildir.

Amaç:
> Şehirlerin yaşayan dijital hafızasını oluşturmak.

Her konum;

- bir anıya,
- bir etkinliğe,
- bir işletmeye,
- bir hikâyeye

ev sahipliği yapabilir.

---

# Temel Mühendislik Prensipleri

1. Feature-First Architecture
2. Clean Architecture
3. Offline-first yaklaşımı
4. Riverpod Code Generation
5. Firebase Backend
6. Test edilebilir modüler yapı
7. Tek sorumluluk ilkesi (SRP)
8. Reusable UI Components

---

# Teknoloji Seçimi

| Katman | Teknoloji |
|---|---|
| Framework | Flutter |
| State | Riverpod (@riverpod) |
| Routing | go_router |
| Backend | Firebase |
| Database | Cloud Firestore |
| Storage | Firebase Storage |
| Local Cache | Isar |
| Maps | google_maps_flutter |
| Network | Dio |
| Models | Freezed + json_serializable |

---

# Living City Engine

Living City Engine, haritayı gerçek zamanlı çevresel verilere göre görsel olarak değiştiren katmandır.

Desteklenen durumlar:

- Güneşli
- Yağmurlu
- Karlı
- Sisli
- Fırtınalı
- Gündüz
- Gece

Animasyonlar kullanıcı deneyimini destekler ancak harita okunabilirliğini azaltmaz.

---

# Navigasyon

Alt gezinme:

1. Keşfet
2. Ana Sayfa
3. Oluştur
4. İşletmeler

Üst bölüm:

- Sol: Ayarlar
- Sağ: Profil

Uygulama ilk açıldığında Keşfet ekranı gösterilir.

---

# Kodlama Kuralları

- UI katmanı doğrudan Firebase erişimi yapamaz.
- Repository dışındaki katmanlar datasource kullanamaz.
- Widget'lar mümkün olduğunca stateless olmalıdır.
- Her modül bağımsız geliştirilebilir olmalıdır.
- Her PR derlenebilir durumda olmalıdır.

---

# Sprint 0 Kabul Kriterleri

- Mimari onaylandı.
- Teknoloji seçimi sabitlendi.
- Navigasyon belirlendi.
- Living City Engine tanımlandı.
- v1.0 kapsamı donduruldu.

---

# Antigravity Sprint Prompt

You are the lead Flutter engineer for the Lokasyon project.

Read this document completely before implementing anything.

Rules:
- Do not change the application scope.
- Follow Feature-First Architecture.
- Use Riverpod with code generation.
- Use Firebase as the backend.
- The default screen is Discover (Map).
- Implement no AI features.
- Keep architecture modular and production-ready.
- Do not generate placeholder implementations.
- Every module must compile.
- Run flutter analyze and fix all issues before finishing.
