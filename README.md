<div align="center">

<img src="assets/images/logo.png" alt="Konum Noktam Logo" width="150"/>

# 📍 Konum Noktam

### Konumlarını kaydet, düzenle ve dilediğin zaman yeniden keşfet.

Flutter ile geliştirilmiş, kullanıcıların kişisel konumlarını harita üzerinde kaydetmelerini, adres ve fotoğraflarla zenginleştirmelerini sağlayan mobil uygulama.

</div>

---

## 📌 Proje Hakkında

**Konum Noktam**, kullanıcıların günlük yaşamlarında önem taşıyan yerleri kişisel bir harita üzerinde saklayabilmeleri için geliştirilmiş bir mobil konum yönetimi uygulamasıdır.

Uygulama sayesinde kullanıcılar harita üzerinden istedikleri noktayı seçebilir, cihazlarının mevcut konumunu kullanabilir veya adres araması yapabilir. Seçilen konumun adres bilgileri otomatik olarak elde edilerek konum adı, kategori, açıklama ve fotoğraflarla birlikte kaydedilebilir.

Supabase altyapısı ile kullanıcı hesapları, konum kayıtları ve fotoğraflar yönetilir. Böylece her kullanıcı kendi konum arşivini oluşturabilir ve kayıtlarına kişisel olarak erişebilir.

### 🎯 Projenin Amacı

Geleneksel harita uygulamalarındaki konum işaretleme deneyimini kişisel bir konum arşivine dönüştürmek amaçlanmıştır.

Projenin temel hedefleri:

- Önemli konumları harita üzerinden kolayca kaydedebilmek.
- Seçilen koordinatların adres bilgilerini otomatik olarak elde etmek.
- Konumları kategoriler ve açıklamalarla düzenlemek.
- Konumlara fotoğraf ekleyerek görsel bir arşiv oluşturmak.
- Kayıtlı konumları arama, filtreleme ve sıralama yoluyla yönetmek.
- Favori konumlara hızlı erişim sağlamak.
- Kullanıcı verilerini birbirinden bağımsız ve güvenli şekilde saklamak.
- Kayıtlı konumları harita üzerinde anlaşılır bir şekilde görüntülemek.

---

## 📱 Uygulama Ekranları

Uygulamanın temel ekranları ve kullanıcı arayüzü aşağıda gösterilmiştir.

### Karşılama ve Kullanıcı Girişi

<div align="center">

| Karşılama Ekranı | Giriş Ekranı |
|:---:|:---:|
| <img src="assets/screenshots/welcome.png" width="300" alt="Karşılama ekranı"/> | <img src="assets/screenshots/login.png" width="300" alt="Giriş ekranı"/> |

</div>

### Ana Sayfa ve Harita

<div align="center">

| Ana Sayfa | Harita |
|:---:|:---:|
| <img src="assets/screenshots/home.png" width="300" alt="Ana sayfa"/> | <img src="assets/screenshots/map.png" width="300" alt="Harita ekranı"/> |

| Harita İşaretçileri | Konum Seçimi |
|:---:|:---:|
| <img src="assets/screenshots/map_markers.png" width="300" alt="Harita işaretçileri"/> | <img src="assets/screenshots/location_selection.png" width="300" alt="Konum seçimi"/> |

</div>

### Konum Kaydetme ve Fotoğraf Yönetimi

<div align="center">

| Konum Ekleme | Konum Fotoğrafları |
|:---:|:---:|
| <img src="assets/screenshots/add_location.png" width="300" alt="Konum ekleme"/> | <img src="assets/screenshots/location_photos.png" width="300" alt="Konum fotoğrafları"/> |

</div>

### Kayıtlı Konumlar ve Detaylar

<div align="center">

| Kayıtlı Konumlar | Konum Detayları |
|:---:|:---:|
| <img src="assets/screenshots/saved_locations.png" width="300" alt="Kayıtlı konumlar"/> | <img src="assets/screenshots/location_details.png" width="300" alt="Konum detayları"/> |

| Fotoğraf Galerisi | Profil |
|:---:|:---:|
| <img src="assets/screenshots/location_gallery.png" width="300" alt="Fotoğraf galerisi"/> | <img src="assets/screenshots/profile.png" width="300" alt="Profil ekranı"/> |

| Profil ve Güvenlik |
|:---:|
| <img src="assets/screenshots/profile_security.png" width="300" alt="Profil güvenlik ekranı"/> |

</div>

---

## ✨ Temel Özellikler

### 🔐 Kullanıcı Yönetimi
- E-posta ve parola ile kullanıcı kaydı ve girişi.
- Oturum yönetimi ve güvenli çıkış.
- Parola sıfırlama ve parola güncelleme.
- Kullanıcıya özel profil bilgileri.

### 🗺️ Harita ve Konum İşlemleri
- OpenStreetMap tabanlı etkileşimli harita.
- Harita üzerinden konum seçimi.
- Cihazın mevcut konumunu görüntüleme.
- Enlem ve boylam bilgilerinin elde edilmesi.
- Ters geocoding ile adres bilgilerinin alınması.
- Adres arama ve arama sonuçları üzerinden haritaya gitme.
- Kayıtlı konumların harita üzerinde gösterilmesi.
- Yakın konumlar için özel işaretçi kümelendirme sistemi.

### 📌 Konum Yönetimi
- Yeni konum kaydetme.
- Konum adı, kategori ve adres bilgilerini düzenleme.
- Konum detaylarını görüntüleme.
- Konumları favorilere ekleme ve favorilerden çıkarma.
- Kayıtlı konumları arama, filtreleme ve sıralama.
- Konum kayıtlarını silme.

### 📸 Fotoğraf Yönetimi
- Kamera veya galeri üzerinden fotoğraf ekleme.
- Her konuma en fazla 5 fotoğraf ekleyebilme.
- Fotoğrafları konum detaylarında görüntüleme.
- Fotoğrafları büyüterek inceleme.
- Eklenen fotoğrafları silme.
- Kullanıcıya özel fotoğraf erişimi.

### 👤 Profil Yönetimi
- Profil bilgilerini görüntüleme ve düzenleme.
- Ad soyad ve telefon bilgilerini kaydetme.
- Profil simgesi seçme.
- Parola değiştirme.


---

## 🛠️ Kullanılan Teknolojiler

Konum Noktam, Flutter tabanlı bir mobil uygulama olarak geliştirilmiştir. Uygulamanın arayüz, harita, konum servisleri, kimlik doğrulama ve veri yönetimi ihtiyaçları farklı teknolojiler kullanılarak karşılanmaktadır.

### Teknoloji Altyapısı

| Teknoloji | Kullanım Amacı |
|:---|:---|
| **Flutter** | Android ve iOS platformları için mobil uygulama arayüzünün geliştirilmesi. |
| **Dart** | Uygulamanın iş mantığının ve arayüz bileşenlerinin yazılması. |
| **Supabase** | Kimlik doğrulama, PostgreSQL veritabanı ve fotoğraf depolama işlemleri. |
| **OpenStreetMap** | Harita görüntülerinin sağlanması. |
| **Photon API** | Adres ve konum arama işlemleri. |
| **Nominatim API** | Adres arama ve koordinatlardan adres bilgisi elde etme (reverse geocoding). |
| **Türkiye API** | İl bilgilerinin alınması. |
| **Geolocator** | Cihazın mevcut konumunun elde edilmesi ve konum izinlerinin yönetilmesi. |
| **HTTP** | Harici servislerle HTTP üzerinden iletişim kurulması. |

### Flutter Paketleri

Projede kullanılan temel Flutter paketleri:

| Paket | Sürüm | Görevi |
|:---|:---:|:---|
| `supabase_flutter` | ^2.18.3 | Supabase servislerine erişim, Auth, veritabanı ve Storage işlemleri. |
| `flutter_map` | ^8.3.2 | OpenStreetMap tabanlı harita arayüzünün oluşturulması. |
| `latlong2` | ^0.10.1 | Enlem ve boylam koordinatlarının modellenmesi. |
| `geolocator` | ^14.1.2 | Cihaz konumunun alınması ve konum izinlerinin kontrol edilmesi. |
| `http` | ^1.6.0 | Photon, Nominatim ve Türkiye API istekleri. |
| `image_picker` | ^1.2.4 | Cihaz galerisinden fotoğraf seçilmesi. |
| `camera` | ^0.12.2 | Uygulama içerisinden fotoğraf çekilmesi. |
| `flutter_map_animations` | ^0.11.0 | Harita hareketlerinin animasyonlu gerçekleştirilmesi. |
| `flutter_test` | Flutter SDK | Otomatik testlerin yazılması ve çalıştırılması. |
| `flutter_lints` | ^6.0.0 | Kod kalitesinin ve Dart yazım standartlarının kontrol edilmesi. |
| `flutter_launcher_icons` | ^0.14.4 | Android ve iOS uygulama simgelerinin oluşturulması. |

---

## 🏗️ Yazılım Mimarisi

Konum Noktam geliştirilirken **Clean Architecture prensiplerinden yararlanan Feature-First (özellik odaklı) bir klasör yapısı** benimsenmiştir.

Bu yaklaşımda uygulama, yaptığı işleve göre özelliklere ayrılır. Her özellik kendi içerisinde veri erişimi, iş mantığı ve kullanıcı arayüzü katmanlarını barındırır.

Bu mimari sayesinde:

- Kodun okunabilirliği ve sürdürülebilirliği artırılır.
- Farklı özelliklerin sorumlulukları birbirinden ayrılır.
- Veri erişimi ile kullanıcı arayüzü arasındaki bağımlılık azaltılır.
- İş mantığı use case sınıfları üzerinden yönetilir.
- Test edilebilirlik kolaylaştırılır.
- Yeni özelliklerin mevcut yapıya eklenmesi daha düzenli hâle gelir.

### Katmanların Görevleri

#### 1. Presentation Layer

Kullanıcının uygulamayla etkileşim kurduğu katmandır.

Bu katmanda:
- Flutter ekranları (Screens),
- Kullanıcı arayüzü bileşenleri (Widgets),
- Controller sınıfları,
- Form ve ekran durumlarının yönetimi

yer alır.

Örneğin kullanıcı haritadan bir nokta seçtiğinde veya kayıtlı konumlarını görüntülediğinde ilgili ekran ve controller sınıfları çalışır.

#### 2. Domain Layer

Uygulamanın iş kurallarını ve temel operasyonlarını barındırır.

Bu katmanda:
- Repository arayüzleri,
- Entity sınıfları,
- Use Case sınıfları

bulunur.

Use Case sınıfları belirli bir işlevi temsil eder. Örneğin kayıtlı konumları getirme, favori durumunu değiştirme, konum silme ve parola güncelleme işlemleri ayrı use case sınıfları üzerinden yürütülür.

Repository arayüzleri ise veri işlemlerinin hangi sözleşmeye göre gerçekleştirileceğini tanımlar.

#### 3. Data Layer

Uygulamanın dış veri kaynaklarıyla iletişim kurduğu katmandır.

Bu katmanda:
- Remote Data Source sınıfları,
- Repository implementasyonları,
- Harici servislerle iletişim kuran veri erişim bileşenleri

yer alır.

Supabase veritabanı, Supabase Storage ve geocoding servislerine yapılan istekler bu katman üzerinden gerçekleştirilir.

#### 4. Core Layer

Uygulamanın farklı özellikleri tarafından ortak kullanılan yapılandırma ve yardımcı bileşenleri içerir.

Bu katmanda:
- Uygulama yapılandırmaları,
- Supabase bağlantı ayarları,
- Dependency wiring (bağımlılıkların oluşturulması),
- Ortak hata yönetimi

bulunur.

### Katmanlar Arasındaki İlişki

Örnek olarak bir konumun kaydedilmesi sürecindeki katman ilişkisi aşağıdaki gibidir:


```mermaid
flowchart TD
    A["Kullanıcı Arayüzü - AddressFormScreen"]
    B["LocationOperationsController"]
    C["LocationOperationsUseCase"]
    D["LocationsRepository"]
    E["LocationsRepositoryImpl"]
    F["LocationsRemoteDataSource"]
    G["Supabase Database"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G

    style A fill:#e8e1ff,stroke:#8064d8,color:#25203a
    style B fill:#e8e1ff,stroke:#8064d8,color:#25203a
    style C fill:#e1f0ff,stroke:#5186c8,color:#25203a
    style D fill:#e1f0ff,stroke:#5186c8,color:#25203a
    style E fill:#e2f4e9,stroke:#4c9870,color:#25203a
    style F fill:#e2f4e9,stroke:#4c9870,color:#25203a
    style G fill:#fff0d9,stroke:#c58b36,color:#25203a
```


Bu akışta kullanıcı arayüzü doğrudan Supabase veritabanıyla iletişim kurmaz. İstek controller ve use case üzerinden repository katmanına iletilir. Veri erişimi, ilgili repository implementasyonu ve remote data source tarafından gerçekleştirilir.

## 📂 Proje Klasör Yapısı

Proje, özellik odaklı bir klasör organizasyonuna sahiptir.

```text
lib/
├── main.dart
├── core/
│   ├── config/
│   │   ├── app_config.dart
│   │   └── supabase_config.dart
│   ├── di/
│   │   ├── auth_dependencies.dart
│   │   ├── locations_dependencies.dart
│   │   └── profile_dependencies.dart
│   └── errors/
│       └── app_exception.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── home/
│   │   └── presentation/
│   ├── locations/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── profile/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   └── camera/
│       └── presentation/
└── navigation/
    └── main_navigation_screen.dart

test/
├── architecture_usecases_test.dart
├── geocoding_remote_data_source_test.dart
└── widget_test.dart

assets/
├── images/
│   └── logo.png
└── screenshots/
    └── ...
```

### Önemli Dosyalar ve Sorumlulukları

| Dosya | Sorumluluk |
|:---|:---|
| `main.dart` | Flutter başlangıcı, Supabase başlatma ve Auth olaylarının yönetimi. |
| `app_config.dart` | Uygulama yapılandırma değerleri. |
| `supabase_config.dart` | Supabase bağlantısının başlatılması. |
| `auth_dependencies.dart` | Kimlik doğrulama bağımlılıklarının oluşturulması. |
| `locations_dependencies.dart` | Konum ve geocoding bağımlılıklarının oluşturulması. |
| `profile_dependencies.dart` | Profil bağımlılıklarının oluşturulması. |
| `auth_controller.dart` | Kimlik doğrulama işlemlerinin yönetimi. |
| `locations_remote_data_source.dart` | Supabase konum ve fotoğraf veri işlemleri. |
| `geocoding_remote_data_source.dart` | Adres arama ve ters geocoding istekleri. |
| `device_location_service.dart` | Cihaz konumu ve izin işlemleri. |
| `map_screen.dart` | Harita, arama, konum işaretçileri ve kümelendirme. |
| `address_form_screen.dart` | Yeni konum oluşturma ve fotoğraf ekleme. |
| `location_detail_screen.dart` | Konum detayları, düzenleme ve fotoğraf yönetimi. |
| `saved_locations_screen.dart` | Kayıtlı konumların listelenmesi ve yönetimi. |
| `main_navigation_screen.dart` | Ana sayfa, harita, konumlar ve profil sekmeleri arasındaki gezinme. |

### Bağımlılık Yönetimi (Dependency Injection)

Projede bağımlılıklar merkezi ve özellik bazlı `Dependencies` sınıfları aracılığıyla oluşturulmaktadır.

- `AuthDependencies`: Kimlik doğrulama veri kaynağı, repository, use case ve controller nesnelerini oluşturur.
- `LocationsDependencies`: Konum veri kaynağı, repository, konum use case'leri ve controller nesnelerini oluşturur.
- `ProfileDependencies`: Profil repository, use case ve controller nesnelerini oluşturur.

Bağımlılıklar constructor üzerinden ilgili sınıflara aktarılır. Projede bu işlemler için ayrı bir genel DI paketi kullanılmamaktadır.

---

## 🗄️ Veritabanı Tasarımı ve Supabase

Konum Noktam uygulamasında kullanıcı hesapları, kayıtlı konumlar, profil bilgileri ve konum fotoğrafları **Supabase** altyapısı kullanılarak yönetilmektedir.

Supabase, PostgreSQL tabanlı ilişkisel veritabanı altyapısının yanı sıra kimlik doğrulama ve dosya depolama hizmetleri de sağlamaktadır.

Uygulamada temel olarak üç veritabanı tablosu kullanılmaktadır:

- `profiles`: Kullanıcı profil bilgilerinin saklanması.
- `konumlar`: Kullanıcıların kaydettiği konumların ve adres bilgilerinin saklanması.
- `konum_fotograflari`: Konumlara ait fotoğraf kayıtlarının tutulması.

### Veritabanı Şeması

```mermaid
erDiagram
    AUTH_USERS ||--o| PROFILES : "has"
    AUTH_USERS ||--o{ KONUMlar : "owns"
    AUTH_USERS ||--o{ KONUM_FOTOGRAFLARI : "uploads"
    KONUMlar ||--o{ KONUM_FOTOGRAFLARI : "contains"

    AUTH_USERS {
        uuid id PK
    }

    PROFILES {
        uuid id PK, FK
        text full_name
        text phone
        text avatar_icon
        timestamptz created_at
        timestamptz updated_at
    }

    KONUMlar {
        int8 id PK
        uuid user_id FK
        float8 enlem
        float8 boylam
        text konum_adi
        text adres
        text il
        text ilce
        text mahalle
        text cadde
        text sokak
        text bina_no
        text daire_no
        text posta_kodu
        text adres_tarifi
        text kategori
        bool is_favorite
        timestamptz created_at
    }

    KONUM_FOTOGRAFLARI {
        int8 id PK
        int8 konum_id FK
        uuid user_id FK
        text foto_yolu
        timestamptz created_at
    }
```

### 1. Profiles Tablosu

`profiles` tablosu, kullanıcıların uygulama içerisindeki profil bilgilerinin saklanması için kullanılmaktadır.

| Alan | Veri Tipi | Açıklama |
|:---|:---|:---|
| `id` | UUID | Kullanıcı kimliği ve Auth tablosuyla ilişki. |
| `full_name` | TEXT | Kullanıcının ad ve soyad bilgisi. |
| `phone` | TEXT | Telefon numarası. |
| `avatar_icon` | TEXT | Seçilen profil simgesi. |
| `created_at` | TIMESTAMPTZ | Profil oluşturulma tarihi. |
| `updated_at` | TIMESTAMPTZ | Profilin son güncellenme tarihi. |

Profil tablosundaki `id` alanı, Supabase Auth tarafından oluşturulan kullanıcı kimliğiyle ilişkilidir.

### 2. Konumlar Tablosu

`konumlar` tablosu, kullanıcıların kaydettiği konumların ve bu konumlara ait adres bilgilerinin tutulduğu ana tablodur.

| Alan | Veri Tipi | Açıklama |
|:---|:---|:---|
| `id` | INT8 | Konumun benzersiz kayıt kimliği. |
| `created_at` | TIMESTAMPTZ | Konumun oluşturulma tarihi. |
| `user_id` | UUID | Konumu kaydeden kullanıcının kimliği. |
| `enlem` | FLOAT8 | Konumun enlem koordinatı. |
| `boylam` | FLOAT8 | Konumun boylam koordinatı. |
| `adres` | TEXT | Birleştirilmiş adres bilgisi. |
| `konum_adi` | TEXT | Kullanıcının belirlediği konum adı. |
| `il` | TEXT | İl bilgisi. |
| `ilce` | TEXT | İlçe bilgisi. |
| `mahalle` | TEXT | Mahalle bilgisi. |
| `cadde` | TEXT | Cadde bilgisi. |
| `sokak` | TEXT | Sokak bilgisi. |
| `bina_no` | TEXT | Bina numarası. |
| `daire_no` | TEXT | Daire numarası. |
| `posta_kodu` | TEXT | Posta kodu. |
| `adres_tarifi` | TEXT | Konuma ait ek adres açıklaması. |
| `kategori` | TEXT | Konum kategorisi. |
| `is_favorite` | BOOLEAN | Konumun favori durumunu belirtir. |

Konumlar tablosunda adres bilgileri ayrı alanlarda tutulmaktadır. Böylece kullanıcılar adreslerini daha düzenli biçimde görüntüleyebilir ve düzenleyebilir.

Kullanılabilen konum kategorileri:

- Ev
- İş
- Okul
- Restoran
- Seyahat
- Alışveriş
- Sağlık
- Diğer

### 3. Konum Fotoğrafları Tablosu

`konum_fotograflari` tablosu, kaydedilen konumlara ait fotoğraf kayıtlarının yönetilmesini sağlar.

| Alan | Veri Tipi | Açıklama |
|:---|:---|:---|
| `id` | INT8 | Fotoğraf kaydının benzersiz kimliği. |
| `konum_id` | INT8 | Fotoğrafın ilişkili olduğu konumun kimliği. |
| `user_id` | UUID | Fotoğrafı yükleyen kullanıcının kimliği. |
| `foto_yolu` | TEXT | Supabase Storage içerisindeki dosya yolu. |
| `created_at` | TIMESTAMPTZ | Fotoğraf kaydının oluşturulma tarihi. |

Fotoğrafların kendisi doğrudan veritabanında tutulmaz. Fotoğraf dosyaları Supabase Storage üzerinde saklanırken dosya yolu ve ilişkili kullanıcı/konum bilgileri veritabanında tutulur.

### Tablolar Arasındaki İlişkiler

Veritabanındaki temel ilişkiler şu şekildedir:

- `profiles.id` alanı, `auth.users.id` alanıyla ilişkilidir.
- `konumlar.user_id` alanı, `auth.users.id` alanına bağlıdır.
- `konum_fotograflari.user_id` alanı, `auth.users.id` alanına bağlıdır.
- `konum_fotograflari.konum_id` alanı, `konumlar.id` alanına bağlıdır.

Bu ilişkiler sayesinde kullanıcı profilleri, konumları ve fotoğrafları arasında bağlantı kurulmaktadır.

---

## 🔐 Veri Güvenliği ve Row Level Security (RLS)

Konum Noktam uygulamasında kullanıcı verilerinin birbirinden bağımsız tutulması amacıyla Supabase **Row Level Security (RLS)** mekanizmasından yararlanılmaktadır.

RLS, veritabanı tabloları üzerinde satır bazlı erişim kontrolü uygulanmasını sağlar.

Uygulamada RLS etkinleştirilmiş temel tablolar:

- `profiles`
- `konumlar`
- `konum_fotograflari`

### Kullanıcı Bazlı Veri Erişimi

Konum kayıtlarında kullanıcı kimliği üzerinden filtreleme yapılmaktadır.

Örneğin uygulama, kayıtlı konumları getirirken oturum açmış kullanıcının kimliğini kullanarak yalnızca ilgili kullanıcıya ait kayıtları sorgular.

Konum işlemlerinde:

- Kullanıcı yalnızca kendi konumlarını görüntüleyebilir.
- Konum ekleme işlemi oturum açmış kullanıcı kimliğiyle gerçekleştirilir.
- Konum güncelleme ve silme işlemlerinde kullanıcı kimliği kontrol edilir.
- Favori güncellemesi ilgili kullanıcıya ait konum kaydı üzerinde yapılır.

### Fotoğraf Erişim Güvenliği

Fotoğraflar için de kullanıcı bazlı erişim kontrolü uygulanmaktadır.

`konum_fotograflari` tablosunda:

- SELECT işlemi fotoğrafın sahibi olan kullanıcıyla sınırlandırılır.
- INSERT işleminde fotoğrafın kullanıcı kimliği doğrulanır ve ilişkili konumun da aynı kullanıcıya ait olması kontrol edilir.
- DELETE işleminde fotoğraf sahibi kontrol edilir.

Fotoğrafların uygulamada görüntülenmesi sırasında Supabase Storage üzerinden süreli imzalı URL oluşturulur. Bu URL'lerin geçerlilik süresi 3600 saniyedir.

### Supabase Storage

Fotoğraflar `konum-fotograflari` isimli Storage bucket içerisinde saklanmaktadır.

| Özellik | Değer |
|:---|:---|
| Bucket adı | `konum-fotograflari` |
| Maksimum dosya boyutu | 5 MB |
| Desteklenen formatlar | JPEG, PNG, WebP |
| Bir konuma eklenebilen fotoğraf sayısı | En fazla 5 |
| Fotoğraf erişimi | Kullanıcı bazlı |

Fotoğraf yükleme sürecinde:

1. Kullanıcı kamera veya galeri üzerinden fotoğraf seçer.
2. Fotoğraf boyutu kontrol edilir.
3. Dosya Supabase Storage üzerine yüklenir.
4. Dosyanın yolu ve ilişkili bilgiler `konum_fotograflari` tablosuna kaydedilir.
5. Fotoğraf görüntülenmek istendiğinde süreli imzalı URL oluşturulur.

Bu yapı, fotoğraf dosyaları ile veritabanındaki fotoğraf kayıtlarının birbirinden ayrı yönetilmesini sağlar.

---


---

## 🔄 Uygulama Akışı ve İşlevsel Bileşenler

Konum Noktam, kullanıcıların hesap oluşturmasından konumlarını kaydetmesine ve yönetmesine kadar uzanan bir işlem akışı üzerine kurulmuştur.

### Genel Kullanıcı Akışı

```mermaid
flowchart TD
    A["Uygulamanın Başlatılması"] --> B["Karşılama Ekranı"]
    B --> C{"Kullanıcı İşlemi"}
    C -->|Giriş Yap| D["Oturum Açma"]
    C -->|Kayıt Ol| E["Yeni Hesap Oluşturma"]
    E --> D
    D --> F["Ana Navigasyon"]
    F --> G["Ana Sayfa"]
    F --> H["Harita"]
    F --> I["Konumlarım"]
    F --> J["Profil"]
    H --> K["Konum Seçimi"]
    K --> L["Adres Bilgilerinin Alınması"]
    L --> M["Konum Kaydetme"]
    M --> I
    I --> N["Konum Detayları"]
    N --> O["Düzenleme / Fotoğraf Yönetimi"]
```

### 1. Kimlik Doğrulama Akışı

Uygulama açıldığında kullanıcı karşılama ekranıyla karşılaşır. Kullanıcı mevcut hesabıyla giriş yapabilir veya yeni bir hesap oluşturabilir.

Kimlik doğrulama işlemleri Supabase Auth üzerinden gerçekleştirilir.

**Kayıt ve giriş işlemleri:**

1. Kullanıcı kayıt veya giriş ekranına yönlendirilir.
2. Gerekli kullanıcı bilgileri girilir.
3. Kimlik doğrulama isteği Supabase Auth servisine iletilir.
4. Başarılı işlem sonucunda kullanıcı oturumu oluşturulur.
5. Kullanıcı uygulamanın ana navigasyon ekranına yönlendirilir.

Uygulamada ayrıca parola sıfırlama ve parola güncelleme işlemleri de bulunmaktadır.

### 2. Harita ve Konum Seçimi

Harita ekranı, uygulamanın temel işlevlerinden biridir.

OpenStreetMap harita verileri `flutter_map` paketi kullanılarak görüntülenir.

Kullanıcı konum seçmek için üç farklı yöntemden yararlanabilir:

- **Haritadan seçim:** Harita üzerinde istediği noktaya dokunarak konum belirleyebilir.
- **Mevcut konum:** Cihazın konum servisleri ve gerekli izinler kullanılarak mevcut konumunu alabilir.
- **Adres araması:** Arama alanına adres veya yer bilgisi girerek ilgili noktaya ulaşabilir.

Seçilen konumun enlem ve boylam bilgileri elde edilir. Ardından adres çözümleme servisleri aracılığıyla konuma ait adres bilgileri alınır.

### 3. Adres Arama ve Geocoding İşlemleri

Uygulamada konumların adres bilgilerini elde etmek için birden fazla harici servisten yararlanılmaktadır.

| Servis | Kullanım |
|:---|:---|
| Photon | Adres ve yer arama. |
| Nominatim Search | Alternatif adres arama ve sonuçların elde edilmesi. |
| Nominatim Reverse | Enlem ve boylam bilgilerinden adres elde edilmesi. |
| Türkiye API | İl bilgilerinin alınması. |

Adres arama sürecinde Photon servisi öncelikli olarak kullanılır. Sonuç elde edilemediğinde Nominatim arama servisine başvurulur.

Arama sonuçlarından biri seçildiğinde harita ilgili koordinata taşınır ve adres bilgileri elde edilir.

Reverse geocoding işlemi sayesinde koordinatlar; il, ilçe, mahalle, cadde, sokak ve diğer adres bileşenlerine dönüştürülebilir.

### 4. Konum Kaydetme Süreci

Kullanıcı harita üzerinden bir nokta belirledikten ve adres bilgileri elde edildikten sonra konum kaydetme ekranına geçebilir.

Kaydetme ekranında:

- Konum adı belirlenir.
- Adres alanları düzenlenebilir.
- Konum kategorisi seçilir.
- Adres tarifi eklenebilir.
- Kamera veya galeri üzerinden fotoğraf seçilebilir.

Gerekli alanlar doğrulandıktan sonra konum bilgileri Supabase veritabanındaki `konumlar` tablosuna kaydedilir.

Fotoğraflar ise Supabase Storage üzerine yüklenir ve fotoğraf kayıtları `konum_fotograflari` tablosunda tutulur.

### 5. Kayıtlı Konumların Yönetimi

Kullanıcının kaydettiği konumlar Konumlarım ekranında listelenir.

Bu ekranda kullanıcı:

- Konumlarını görüntüleyebilir.
- Konum adı veya adres üzerinden arama yapabilir.
- Kategoriye göre filtreleme uygulayabilir.
- Kayıtları tarihe veya ada göre sıralayabilir.
- Yalnızca favori konumlarını listeleyebilir.
- Favori durumunu değiştirebilir.
- Konum detaylarına ulaşabilir.
- Konum kayıtlarını silebilir.

Ayrıca kullanıcı kayıtlı konumlarını harita üzerinde görüntüleyebilir.

### 6. Harita İşaretçileri ve Kümelendirme

Kayıtlı konumlar harita üzerinde işaretçiler aracılığıyla gösterilir.

Harita üzerinde birbirine yakın çok sayıda konum bulunduğunda işaretçilerin üst üste binmesini önlemek amacıyla özel bir kümelendirme yaklaşımı uygulanmıştır.

Kümelendirme sürecinde:

1. Konum koordinatları harita ekranındaki piksel koordinatlarına dönüştürülür.
2. Birbirine belirli piksel mesafesinde bulunan işaretçiler gruplandırılır.
3. Birden fazla konum içeren gruplar sayısal işaretçilerle gösterilir.
4. Kullanıcı kümeye dokunduğunda harita ilgili bölgeye yakınlaşır.
5. Yakınlaştırma sonrasında konumlar ayrı işaretçiler olarak görüntülenebilir.

Tekil konum işaretçilerinde konumun fotoğraf küçük resmi veya kategoriye uygun simge gösterilebilir.

### 7. Konum Detayları ve Düzenleme

Kullanıcı kayıtlı bir konumu seçtiğinde detay ekranına ulaşır.

Bu ekranda konumun:

- Adı ve kategorisi,
- Adres bileşenleri,
- Enlem ve boylam bilgileri,
- Oluşturulma tarihi,
- Fotoğrafları

görüntülenebilir.

Adres ve koordinat bilgileri panoya kopyalanabilir. Konum bilgileri düzenlenebilir ve fotoğraf ekleme veya silme işlemleri gerçekleştirilebilir.

### 8. Fotoğraf Yönetimi

Konumlara fotoğraf eklemek için iki farklı yöntem sunulur:

- Cihaz kamerası ile yeni fotoğraf çekme.
- Galeriden mevcut fotoğraf seçme.

Fotoğraf yönetiminde dosya boyutu ve fotoğraf sayısı kontrol edilir. Bir konuma en fazla 5 fotoğraf eklenebilir ve her fotoğraf için maksimum dosya boyutu 5 MB olarak belirlenmiştir.

Fotoğraflar Supabase Storage üzerinde saklanır. Kullanıcıya ait fotoğraflar yalnızca ilgili kullanıcı tarafından görüntülenebilir.

### 9. Profil ve Hesap Güvenliği

Profil ekranında kullanıcı kendi profil bilgilerini yönetebilir.

Profil işlemleri:

- Ad ve soyad bilgisini güncelleme.
- Telefon numarasını kaydetme.
- Profil simgesini değiştirme.
- Parolayı değiştirme.
- Oturumu kapatma.

Profil bilgileri Supabase üzerindeki `profiles` tablosunda saklanır.

---


---

## 🚀 Kurulum ve Çalıştırma

Konum Noktam projesini yerel geliştirme ortamında çalıştırmak için aşağıdaki adımlar izlenebilir.

### Gereksinimler

Projeyi çalıştırmadan önce aşağıdaki araçların kurulu olması gerekir:

| Araç | Açıklama |
|:---|:---|
| Flutter SDK | Mobil uygulama geliştirme çatısı. |
| Dart SDK | Flutter ile birlikte gelen programlama dili SDK'sı. |
| Android Studio | Android SDK ve emülatör yönetimi. |
| Xcode | iOS uygulaması geliştirme ve simülatör desteği (macOS). |
| Visual Studio Code | Alternatif kod geliştirme ortamı. |
| Git | Kaynak kod yönetimi. |
| Supabase hesabı | Veritabanı, kimlik doğrulama ve Storage altyapısı. |

Flutter SDK sürümü, projenin `pubspec.yaml` dosyasındaki SDK gereksinimiyle uyumlu olmalıdır.

### 1. Projeyi Klonlama

Öncelikle projeyi GitHub üzerinden yerel bilgisayara indirin:

```bash
git clone <https://github.com/zehrakorkmaaz/KonumNoktam.git>
```

Proje dizinine geçin:

```bash
cd konum_uygulamasi
```

### 2. Flutter Bağımlılıklarını Yükleme

Gerekli Flutter paketlerini yüklemek için:

```bash
flutter pub get
```

Flutter geliştirme ortamını kontrol etmek için:

```bash
flutter doctor
```

### 3. Supabase Yapılandırması

Uygulamanın kimlik doğrulama, veritabanı ve fotoğraf depolama işlemlerini gerçekleştirebilmesi için Supabase projesinin yapılandırılması gerekir.

Supabase projesi oluşturulduktan sonra:

1. Supabase Dashboard üzerinden proje URL bilgisi alınır.
2. Project API Keys bölümünden publishable key alınır.
3. Bu bilgiler uygulamanın `lib/core/config/app_config.dart` dosyasında yapılandırılır.

Örnek yapılandırma:

```dart
class AppConfig {
  AppConfig._();

  static const String supabaseUrl = 'YOUR_SUPABASE_URL';

  static const String supabasePublishableKey =
      'YOUR_SUPABASE_PUBLISHABLE_KEY';
}
```

> **Güvenlik notu:** Supabase `service_role` anahtarı mobil uygulamaya kesinlikle eklenmemelidir. İstemci uygulamasında yalnızca uygun erişim politikalarıyla kullanılan publishable key tercih edilmelidir. Gerçek yapılandırma değerlerini herkese açık kaynak kod depolarına eklemeyin.

Supabase tarafında aşağıdaki yapıların da oluşturulmuş olması gerekir:

- `profiles` tablosu
- `konumlar` tablosu
- `konum_fotograflari` tablosu
- `konum-fotograflari` isimli Storage bucket
- İlgili tablo ve Storage erişim politikaları

Veritabanı tabloları ve güvenlik politikaları için README içerisindeki **Veritabanı Tasarımı ve Supabase** bölümüne bakılabilir.

### 4. Android Yapılandırması

Android tarafında uygulamanın internet ve cihaz konum servislerini kullanabilmesi için gerekli izinler tanımlanmıştır.

`android/app/src/main/AndroidManifest.xml` dosyasında kullanılan izinler:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

Bu izinler internet üzerinden harita ve API servislerine erişim ile cihaz konumunun alınmasını destekler.

### 5. iOS Yapılandırması

iOS platformunda kamera ve fotoğraf galerisi erişimi için kullanım açıklamaları `ios/Runner/Info.plist` dosyasında tanımlanmıştır.

Kullanılan izin açıklamaları:

```xml
<key>NSCameraUsageDescription</key>
<string>Konumlarınıza fotoğraf ekleyebilmek için kameraya erişim izni gereklidir.</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Konumlarınıza eklemek üzere galerinizden fotoğraf seçebilmek için erişim izni gereklidir.</string>
```

Uygulama cihaz özelliklerine erişirken işletim sisteminin izin mekanizmalarından yararlanır.

### 6. Uygulamayı Çalıştırma

Bağlı cihazları veya kullanılabilir emülatörleri listelemek için:

```bash
flutter devices
```

Android emülatörlerini listelemek için:

```bash
flutter emulators
```

Uygulamayı çalıştırmak için:

```bash
flutter run
```

Belirli bir cihazda çalıştırmak için:

```bash
flutter run -d <DEVICE_ID>
```

### 7. Kod Analizi ve Testler

Statik kod analizi gerçekleştirmek için:

```bash
flutter analyze
```

Otomatik testleri çalıştırmak için:

```bash
flutter test
```

Testlerin başarılı olması durumunda terminalde test sonuçları görüntülenir.

---

---

## 🧪 Testler ve Kalite Kontrolü

Konum Noktam projesinde temel işlevlerin beklenen şekilde çalıştığını doğrulamak ve kodun güvenilirliğini artırmak amacıyla Flutter test altyapısından yararlanılmıştır.

Projede birim testleri ve widget testleri kullanılarak farklı katmanların davranışları kontrol edilmektedir.

### Test Dosyaları

| Test Dosyası | Test Kapsamı |
|:---|:---|
| `architecture_usecases_test.dart` | Use Case, repository ve controller seviyesindeki işlemlerin test edilmesi. |
| `geocoding_remote_data_source_test.dart` | Photon ve Nominatim servislerine gönderilen HTTP isteklerinin ve dönen adres verilerinin kontrol edilmesi. |
| `widget_test.dart` | Karşılama ekranının ve giriş/kayıt işlemlerine yönlendiren kullanıcı arayüzü etkileşimlerinin test edilmesi. |

### Test Kapsamı

**1. Mimari ve İş Mantığı Testleri**

`architecture_usecases_test.dart` dosyasında uygulamanın farklı işlevleri test edilmektedir.

- Kayıtlı konumların getirilmesi.
- Konumların favori durumunun değiştirilmesi.
- Konum silme işlemleri.
- Konum oluşturma ve fotoğraf ekleme işlemleri.
- Profil işlemlerinin kontrol edilmesi.
- Kullanıcı kimliği ve parola işlemlerinin kontrol edilmesi.
- Geocoding işlemlerinin ilgili veri kaynağına aktarılması.

**2. Geocoding Servis Testleri**

`geocoding_remote_data_source_test.dart` dosyasında harici adres servisleri test edilmektedir.

- Photon API istek parametrelerinin kontrol edilmesi.
- Türkçe dil parametresinin gönderilmesi.
- Koordinat ve JSON verilerinin çözümlenmesi.
- Nominatim adres arama işlemlerinin kontrol edilmesi.
- Reverse geocoding sonuçlarının işlenmesi.

HTTP isteklerinin test edilmesi sırasında `MockClient` kullanılarak gerçek servis çağrıları yerine kontrollü test yanıtlarından yararlanılmaktadır.

**3. Widget Testleri**

`widget_test.dart` dosyasında kullanıcı arayüzünün temel davranışları kontrol edilmektedir.

- Karşılama ekranının görüntülenmesi.
- Giriş ekranına yönlendirme.
- Kayıt ekranına yönlendirme.

### Test Sonuçları

Testler aşağıdaki komut kullanılarak çalıştırılmıştır:

```bash
flutter test
```

Son gerçekleştirilen test çalıştırmasında:

- **Toplam başarılı test:** 10
- **Başarısız test:** 0

Testlerin tamamı başarıyla sonuçlanmıştır.

---

## ⚠️ Hata Yönetimi

Uygulamada farklı katmanlarda meydana gelebilecek hataların kontrollü şekilde ele alınması amaçlanmıştır.

### Ortak Hata Yönetimi

`AppException` sınıfı, uygulama genelinde kullanılan ortak hata yapısını temsil eder.

Bu yapı sayesinde farklı işlemler sırasında meydana gelen hataların daha düzenli şekilde ele alınması ve kullanıcıya anlaşılır hata mesajları sunulması hedeflenmiştir.

### Konum ve İzin Hataları

Cihaz konumu alınırken karşılaşılabilecek durumlar kontrol edilmektedir:

- Konum servisinin kapalı olması.
- Konum izninin reddedilmesi.
- Konum izninin kalıcı olarak engellenmesi.
- Cihaz konumunun alınamaması.

Bu durumlarda kullanıcıya gerekli bilgilendirmeler sunulur.

### Harici Servis Hataları

Photon ve Nominatim servisleriyle gerçekleştirilen isteklerde HTTP yanıtları ve dönen verilerin çözümlenmesi kontrol edilir.

Servisten beklenen sonuç alınamadığında alternatif adres arama yaklaşımı kullanılabilir veya kullanıcıya uygun bilgilendirme gösterilir.

### Fotoğraf İşlemlerindeki Hatalar

Fotoğraf yükleme sürecinde dosya boyutu ve yükleme işlemleri kontrol edilir.

Fotoğraf dosyasının yüklenmesi ile veritabanındaki fotoğraf kaydının oluşturulması ayrı işlemler olarak yönetilir. Veritabanı kaydı başarısız olduğunda yüklenen dosyanın temizlenmesine yönelik işlem uygulanır.

---

## 🚧 Bilinen Sınırlamalar

Uygulamanın mevcut sürümünde aşağıdaki noktalar geliştirmeye açık alanlar olarak değerlendirilmektedir:

- Harita görüntüleri ve adres arama işlemleri internet bağlantısına ihtiyaç duyar.
- Photon ve Nominatim servislerinden alınan adres sonuçları her zaman tam ve hatasız olmayabilir.
- Harici servislerin yanıt süreleri ve kullanılabilirliği uygulamanın bazı işlevlerini etkileyebilir.
- Mevcut fotoğraf yönetimi bir konum için en fazla 5 fotoğrafla sınırlandırılmıştır.
- Çevrimdışı konum görüntüleme ve veri senkronizasyonu kapsamlı bir özellik olarak henüz sunulmamaktadır.

---

## 🔮 Gelecek Geliştirmeler

Konum Noktam uygulamasının ilerleyen sürümlerinde aşağıdaki geliştirmeler değerlendirilebilir:

- Çevrimdışı kullanım ve yerel veri önbellekleme desteğinin geliştirilmesi.
- Adres doğrulama ve geocoding sonuçlarının iyileştirilmesi.
- Konumlar için daha gelişmiş filtreleme ve arama seçenekleri.
- Harita üzerinde daha gelişmiş işaretçi ve kümelendirme seçenekleri.
- Otomatik entegrasyon testlerinin artırılması.
- CI/CD süreçlerinin projeye eklenmesi.
- Erişilebilirlik ve farklı dil desteğinin geliştirilmesi.
- Kullanıcı verileri için dışa aktarma ve yedekleme özelliklerinin eklenmesi.

Bu geliştirmeler, uygulamanın kullanılabilirliğini, sürdürülebilirliğini ve farklı kullanım senaryolarına uyumunu artırmayı hedeflemektedir.

---

