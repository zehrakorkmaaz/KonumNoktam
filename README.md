# Mobil Konum Kaydetme

Flutter ile geliştirilen bu uygulama, kullanıcıların önemli yerleri harita üzerinden seçip açıklama ve fotoğraflarıyla kaydetmesini, daha sonra haritada veya kayıtlı konumlar listesinde bulmasını sağlar. Kimlik doğrulama, konum verileri ve fotoğraf kayıtları Supabase üzerinden yönetilir.

> Bu doküman mevcut kaynak kod ve proje yapılandırmalarına dayanır. Veritabanı şeması ve RLS politikaları depoda bulunmadığından, Supabase tarafındaki kesin kolon tipleri ve politika ifadeleri doğrulanamamaktadır.

## Projenin amacı ve kullanım senaryosu

Uygulama, sık gidilen veya hatırlanması gereken yerleri tek bir kişisel haritada saklama ihtiyacını karşılar. Kullanıcı e-posta ve parola ile hesap oluşturup giriş yaptıktan sonra Türkiye merkezli haritada bir nokta seçebilir, GPS konumunu kullanabilir veya adres arayabilir. Seçilen noktaya ad, kategori, adres bileşenleri ve fotoğraflar ekleyip kaydedebilir; kayıtlarını listeleyebilir, favorileyebilir, düzenleyebilir veya silebilir.

Hedef kullanıcı, konumlarını kişisel olarak düzenli biçimde saklamak isteyen mobil kullanıcıdır. Paylaşımlı konum akışı veya başka kullanıcıları keşfetme işlevi kaynak kodda görülmemektedir.

## Temel özellikler

- E-posta/parola ile Supabase Auth kayıt ve giriş, oturumu kapatma.
- E-posta üzerinden parola sıfırlama isteği; kurtarma bağlantısından parola belirleme.
- Profilde ad, telefon ve ikon/avatar seçimi; mevcut parola doğrulanarak parola değiştirme.
- OpenStreetMap döşemeleriyle Türkiye merkezli harita; haritaya dokunarak nokta seçme.
- Geolocator üzerinden cihaz konumunu alma ve izin/konum servisi durumunu ele alma.
- Photon ile yakınlık bağlamlı arama; Nominatim ile Türkiye içi metin araması ve ters geocoding.
- Konum oluşturma, listeleme, haritada görüntüleme, ayrıntı, düzenleme, favori ve silme.
- Galeriden görsel seçme veya uygulama içi kamera ekranında fotoğraf çekme; konum başına en çok 5 fotoğraf ve dosya başına 5 MiB kontrolü.
- Supabase Storage'a fotoğraf yükleme; veritabanında dosya yolu tutma ve süreli imzalı URL ile görüntüleme.
- Harita işaretçileri için ekranda mesafeye göre özel kümeleme mantığı.

## Teknolojiler

| Teknoloji/paket | Kullanım |
|---|---|
| Flutter, Dart | Arayüz ve uygulama mantığı. `pubspec.yaml` Dart SDK aralığını `^3.13.5` olarak bildirir; bu, kurulu kesin Flutter/Dart sürümünü kanıtlamaz. |
| `supabase_flutter` | Supabase başlatma, Auth, Postgres tabloları ve Storage işlemleri. |
| `flutter_map`, `latlong2` | Harita bileşeni ve koordinat modelleri. |
| OpenStreetMap | `tile.openstreetmap.org` harita döşemeleri. |
| `geolocator` | Konum servisi kontrolü, izin isteme ve mevcut konum. |
| `http` | Photon, Nominatim ve Türkiye il verisi HTTP istekleri. |
| Photon / Nominatim | Adres arama ve ters geocoding. |
| `image_picker` | Galeriden görsel seçimi. |
| `camera` | Kamera ekranı üzerinden fotoğraf çekimi. |
| `flutter_map_animations` | Harita kamera hareketleri için animasyon denetleyicisi. |

## Ekranlar ve işlevler

- **Başlangıç:** Giriş ve hesap oluşturma ekranlarına geçiş.
- **Kayıt / Giriş:** Supabase Auth işlemleri. Kayıt sonrası e-posta doğrulama davranışı Supabase projesi ayarlarına bağlıdır.
- **Parolamı unuttum / parola sıfırlama:** E-posta gönderimi ve Supabase Auth kurtarma olayıyla parola belirleme. Kodda varsayılan `redirectTo` değeri `http://localhost:8080` olarak verilmiştir; canlı URL ve mobil deep link yapılandırması ayrıca ayarlanmalıdır.
- **Ana gezinme:** Ana sayfa, Harita, Kayıtlı Konumlar ve Profil sekmeleri.
- **Ana sayfa:** Profil özeti, kayıtlı/favori konum sayıları ve son konumlar.
- **Harita:** Kayıtlı işaretçiler, özel kümeler, arama ve GPS'e gitme; harita üzerinden yeni konum seçimi.
- **Adres formu:** Konum adı, kategori, adres ve fotoğraflarla kayıt oluşturma.
- **Kayıtlı Konumlar:** Kayıtları görüntüleme, filtreleme, favoriye alma/silme ve haritada seçilen yere gitme.
- **Konum ayrıntısı / düzenleme:** Konum verisi ve fotoğrafları görüntüleme, fotoğraf ekleme/silme, konumu güncelleme.
- **Profil:** Ad, telefon ve avatar ikonu; parola değiştirme. Avatar işlemi profil tablosundaki `avatar_icon` ikon anahtarını saklar; profil fotoğrafı yükleme akışı değildir.

## Mimari yaklaşım

Kod, `features` altında özelliklere ayrılmış katmanlı bir yapı izler. Locations ve Auth tarafında Data, Domain ve Presentation klasörleri; Profile tarafında da aynı yönde ayrım bulunur. Bu yapı tam tipli bir domain modeli kullanmıyor: konum ve profil verilerinin önemli bölümü `Map<String, dynamic>` olarak taşınıyor. Kamera ekranı ise Presentation altında doğrudan cihaz API'sini kullanır.

- **Presentation:** Flutter ekranları, form durumu ve `AuthController`, `SavedLocationsController`, `LocationOperationsController`, `ProfileController` gibi aracı controller'lar.
- **Domain:** Repository sözleşmeleri ve işlev başına use case sınıfları. Konum işlemlerinde `LocationOperationsUseCase`, kayıt/favori/silme use case'leri; geocoding için `LocationGeocodingUseCase` bulunur.
- **Data:** Supabase ve HTTP'ye erişen remote data source'lar ile repository implementasyonları. `DeviceLocationService`, Geolocator çağrılarını sarar.
- **Dependency wiring:** `AuthDependencies`, `LocationsDependencies`, `ProfileDependencies` sınıfları nesneleri elle oluşturur. Ayrı bir DI paketi veya genel servis locator kullanılmıyor.
- **Hata dönüşümü:** Bazı repository implementasyonları PostgREST hatalarını `AppException` biçimine dönüştürür.

Örnek kayıt akışı:

```mermaid
flowchart LR
  UI[Adres formu] --> C[LocationOperationsController]
  C --> U[LocationOperationsUseCase]
  U --> R[LocationsRepository]
  R --> RI[LocationsRepositoryImpl]
  RI --> DS[LocationsRemoteDataSource]
  DS --> DB[(Supabase konumlar tablosu)]
  UI --> G[GeocodingUseCase]
  G --> GD[GeocodingRemoteDataSource]
  GD --> EXT[Photon / Nominatim]
```

Kimlik doğrulama akışı aynı modelin Auth sürümüdür: ekran → `AuthController` → use case → `AuthRepository` / `AuthRepositoryImpl` → `AuthRemoteDataSource` → Supabase Auth. Oturum başlatma ve kurtarma olayını dinleme `main.dart` içinde yapılır.

## Proje yapısı

```text
lib/
├── main.dart                         # Supabase başlatma, Auth olayları, başlangıç ekranı
├── navigation/
│   └── main_navigation_screen.dart   # Alt sekme gezinmesi
├── core/
│   ├── config/                       # Supabase başlatma ve uygulama yapılandırması
│   ├── di/                           # Özellik bağımlılıklarını elle bağlama
│   └── errors/                       # AppException
└── features/
    ├── auth/{data,domain,presentation}/
    ├── home/presentation/screens/
    ├── locations/{data,domain,presentation}/
    │   └── data/services/device_location_service.dart
    ├── profile/{data,domain,presentation}/
    └── camera/presentation/screens/
```

Öne çıkan dosyalar: `locations_remote_data_source.dart` Supabase konum/fotoğraf sorguları ve Storage işlemlerini; `geocoding_remote_data_source.dart` Photon/Nominatim isteklerini; `map_screen.dart` harita, arama ve kümeleri; `address_form_screen.dart` konum ve ilk fotoğrafları kaydetmeyi; `location_detail_screen.dart` fotoğraf galerisi ve düzenleme girişini yönetir.

## Veritabanı ve Supabase tasarımı

Kaynak koddaki sorgular şu tablo ve alanların kullanıldığını gösterir. Bu liste uygulamanın sorguladığı alanları ifade eder; eksiksiz SQL şeması değildir.

| Tablo | Kodda kullanılan alanlar / amaç |
|---|---|
| `konumlar` | Kullanıcıya ait kayıtlar: `id`, `user_id`, `created_at`, `enlem`, `boylam`, `adres`, `konum_adi`, `kategori`, `is_favorite`; form ve düzenlemede ek adres alanları da gönderilebilir. |
| `konum_fotograflari` | Fotoğraf ilişkisi: `id`, `konum_id`, `user_id`, `foto_yolu`, `created_at`. Dosyanın kendisi tabloda değil Storage'da tutulur. |
| `profiles` | `id`, `full_name`, `phone`, `avatar_icon`, `updated_at`. `id` oturum kullanıcısının kimliği olarak kullanılır. |

Kod `konumlar.user_id`, `konum_fotograflari.user_id` ile kullanıcı filtresi uygular; ekleme sırasında kullanıcı kimliğini oturumdan yazar. Bu istemci tarafı filtreler RLS'nin yerine geçmez. Repoda SQL migration/şema veya RLS policy dosyası bulunmadı; tablo ilişkileri, foreign key/cascade davranışı, zorunlu alanlar ve gerçek RLS ifadeleri Supabase Dashboard veya ayrı migration kaynağından doğrulanmalıdır.

Fotoğraflar `konum-fotograflari` adlı bucket'a yüklenir. Kod `foto_yolu` değerini metadata olarak kaydeder ve `createSignedUrl` ile bir saat geçerli URL üretir. Uygulama bu URL ile fotoğrafları ekranda gösterir. Bucket'ın gerçekten private olup olmadığı, Storage policy'leri ve boyut sınırları kaynakta doğrulanmıyor.

## Veri akışları

### Haritada adres arama ve nokta seçimi

Arama ekranı sorguya göre Photon ve Nominatim data source metotlarını çağırır; sonuçtaki koordinata harita taşınır. Haritaya dokunma veya seçimde koordinat ters geocoding için Nominatim'e gönderilir. Dönen adres parçaları form alanlarına aktarılır. GPS akışında `DeviceLocationService`, önce konum servisinin açık ve iznin uygun olup olmadığını kontrol eder, ardından Geolocator'dan koordinat alır.

### Fotoğraf yükleme ve gösterme

```mermaid
sequenceDiagram
  participant E as Ekran
  participant C as Controller / Use case
  participant D as LocationsRemoteDataSource
  participant S as Supabase Storage
  participant T as Supabase tabloları
  E->>E: Galeri veya uygulama kamerasından dosya seç
  E->>C: Konum kimliği, yol ve byte verisi
  C->>D: addLocationPhoto
  D->>S: uploadBinary(bucket, path)
  D->>T: konum_fotograflari satırını ekle
  Note over D,T: Satır ekleme başarısızsa yüklenen nesne silinmeye çalışılır
  E->>C: Fotoğrafları getir
  C->>D: getLocationPhotos
  D->>T: kullanıcı ve konum filtresiyle yolları getir
  D->>S: süreli signed URL oluştur
  D-->>E: Fotoğraf metadata'sı ve signed_url
```

### Parola kurtarma

Forgot-password ekranı `resetPasswordForEmail` çağırır. `main.dart`, Supabase Auth `passwordRecovery` olayını izleyerek sıfırlama ekranını açar; web'de URL'deki PKCE `code` değerini `getSessionFromUrl` ile işler. Başarılı akışın üretimde çalışması için Supabase Redirect URLs ile uygulama yönlendirme/deep link ayarlarının aynı hedefi kullanması gerekir.

## Kurulum gereksinimleri

- Flutter SDK (Dart SDK aralığı: `pubspec.yaml` içinde `^3.13.5`). Kesin Flutter sürümü repo tarafından sabitlenmemiştir.
- Android Studio/Android SDK ve fiziksel cihaz veya emülatör; iOS/macOS hedefleri için ilgili Apple araç zinciri.
- Çalışan Supabase projesi; Auth, tablolar, Storage bucket ve erişim politikaları.
- Harita kutucukları ve geocoding servisleri için internet bağlantısı.

## Bilgisayarda çalıştırma

```bash
git clone <depo-adresi>
cd konum_uygulamasi
flutter --version
flutter pub get
flutter run
```

Android cihaz/emülatör için `flutter devices` ile cihazı kontrol edin ve gerekirse `flutter run -d <cihaz-id>` kullanın. Repoda Supabase değerleri şu anda `lib/core/config/app_config.dart` içinde tanımlı. Kendi projenize ait URL ve **publishable/anon** istemci anahtarını bu yapılandırmaya yerleştirin; service-role anahtarını mobil uygulamaya hiçbir zaman koymayın. Tercihen yapılandırmayı derleme zamanı değişkenleri veya güvenli dağıtım yapılandırmasıyla yönetin; istemci tarafı publishable anahtar gizli kabul edilmez.

> Kaynakta gerçek bir Supabase URL'si ve publishable anahtar bulunduğu için README'ye kopyalanmamıştır. Anahtar istemci anahtarı olsa da, paylaşım öncesinde doğru proje için üretildiğini ve RLS/Storage politikalarının güvenli olduğunu doğrulayın.

## Supabase yapılandırması

1. Supabase projesinde e-posta Auth sağlayıcısını ve kayıt/doğrulama tercihlerini ayarlayın.
2. `konumlar`, `konum_fotograflari`, `profiles` tablolarını kodun beklediği alanlarla oluşturun. Alan türleri, primary/foreign key ve null kuralları depoda belgelenmediğinden, uygulama sorgularından hareketle eksiksiz şema varsaymayın.
3. Her kullanıcı yalnızca kendi kayıtlarını okuyup yazabilecek şekilde `user_id`/`id = auth.uid()` temelli RLS politikaları tanımlayın. Storage işlemlerinde de kullanıcıya ve dosya yoluna göre yetki sınırı koyun.
4. `konum-fotograflari` bucket'ını oluşturun. Erişim politikalarını imzalı URL kullanımıyla uyumlu ve kullanıcıya özel olacak biçimde ayarlayın.
5. Auth Redirect URLs içine kullanılan parola kurtarma adresini ekleyin. Kodun mevcut varsayılanı `http://localhost:8080` olup Android cihazda doğrudan aynı şekilde kullanılabilir bir adres değildir; mobil deep link/uygulama bağlantısı kurulumunu ayrıca tamamlayın.
6. `lib/core/config/app_config.dart` Supabase URL ve publishable anahtarını kendi proje değerlerinizle yapılandırın.

## Android cihazda çalıştırma

Android manifesti `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_FINE_LOCATION` ve `ACCESS_COARSE_LOCATION` izinlerini bildirir. Konum izni uygulama içinden istenir; kullanıcı reddederse veya konum servisi kapalıysa mevcut konum özelliği çalışmaz. Galeri seçimi `image_picker` platform davranışlarına bağlıdır. Uygulama içi kamera `camera` paketiyle yazılmıştır; ancak depodaki Android manifestinde `CAMERA` izni görünmediğinden fiziksel cihazda ayrıca doğrulanmalıdır.

```bash
flutter devices
flutter run -d <android-cihaz-id>
```

Projedeki Android uygulama kimliği `com.example.konum_uygulamasi`, Gradle Java/Kotlin hedefi 17'dir. Yayın dağıtımı için bu örnek application ID'yi, release imzalama yapılandırmasını ve izin/redirect ayarlarını projeye göre gözden geçirin. Mevcut Gradle release yapılandırması debug anahtarına işaret ediyor.

## Harita ve adres servisleri

- Harita döşemeleri `https://tile.openstreetmap.org/{z}/{x}/{y}.png` adresinden yüklenir; başlangıç merkezi yaklaşık `39, 35` ve zoom `5.5` değeridir.
- Photon araması `photon.komoot.io` API'sini Türkçe dil, 8 sonuç ve harita merkez koordinatlarıyla çağırır.
- Nominatim araması `nominatim.openstreetmap.org/search` uç noktasını Türkiye ülke kodu ve Türkçe dil ile kullanır. Ters geocoding aynı servisin `/reverse` uç noktasındadır.
- İl listesi ayrıca `turkiyeapi.dev/api/v1/provinces` kaynağından alınır.
- Servislerin kullanılabilirliği, kullanım politikaları ve hız sınırları uygulama dışı hizmetlere bağlıdır. Uygulama özelinde proxy/cache altyapısı görünmüyor.

## Güvenlik ve kullanıcı verileri

- Supabase publishable/anon anahtarı istemci uygulamada bulunabilir; service-role gibi yönetici anahtarları istemciye eklenmemelidir.
- Kaynak kodda kullanıcı kimliğiyle eşleşen sorgu filtreleri vardır. Bunlar tek başına güvenlik sınırı değildir; veritabanı ve Storage RLS/policy ayarları zorunludur.
- Fotoğraf URL'leri kodda bir saatlik imzalı URL olarak oluşturulur. Bunlar süreli erişim bağlantılarıdır; bağlantıyı alan kişi geçerlilik süresince görsele erişebilir.
- Konum ve fotoğraflar kişisel veri niteliği taşıyabilir. Gerçek kullanıcı verisiyle yayına çıkmadan önce erişim politikaları, veri saklama/silme davranışı ve gizlilik bilgilendirmesi gözden geçirilmelidir.

## Bilinen sınırlamalar ve doğrulanamayan noktalar

- Depoda SQL şeması, migration veya RLS/Storage policy tanımı görülmedi. Veritabanı kurulum adımları bu nedenle alan adlarıyla sınırlı tutuldu.
- Harita kümelemesi `map_screen.dart` içinde ekrandaki koordinat uzaklığına göre uygulanan özel bir algoritmadır; `flutter_map_marker_cluster` gibi ayrı bir paket kullanılmıyor. Davranış, kodda zoom tabanlı coğrafi kümeleme garantisi olarak tanımlanmamalıdır.
- Avatar görseli seçme/yükleme yok; yalnızca ikon tercihi saklanıyor.
- Android manifestinde `CAMERA` izni beyanı görülmüyor. `camera` paketi kullanılıyor olsa da, fiziksel Android cihazda kamera başlatma/izin akışı ayrıca doğrulanmalı; mevcut manifest tek başına bu işlevin Android'de sorunsuz çalıştığını kanıtlamaz.
- Parola kurtarma için kodda localhost yönlendirmesi bulunuyor. Cihaz ve yayımlanmış sürüm için uygun URI ayarı gereklidir.
- Android release imzası debug yapılandırmasına bağlı; mağaza dağıtımına hazır release imzalama ayarı repo tarafından sağlanmıyor.
- Flutter SDK'nın kurulu kesin sürümü bu incelemede doğrulanamadı; `flutter --version` çağrısı yerel SDK cache'ine yazma izni hatası verdi. Paket sürüm aralıkları `pubspec.yaml` üzerinden doğrulanmıştır.
- Depoda `ocation_operations_controller.dart` adında yazımı farklı/tekrarlı bir controller dosyası bulunuyor; DI kaydı doğru adlandırılmış `location_operations_controller.dart` dosyasını kullanıyor. Bu durum dokümantasyon notudur; kod değiştirilmemiştir.

## Gelecekte geliştirilebilecek çalışmalar

- Veritabanı şeması, migration ve RLS/Storage policy'lerini sürüm kontrolüne alınmış kurulum belgeleriyle sunmak.
- Parola kurtarma için web ve mobil yönlendirme URI'lerini platform bazında tanımlamak.
- Harita/geocoding isteklerinde hata, oran sınırı ve servis erişilemezliği durumlarını görünür biçimde ele almak.
- Güvenlik kurallarını ve fotoğraf/konum yaşam döngüsünü otomatik entegrasyon testleriyle doğrulamak.
- Yayın imzalama, uygulama kimliği ve dağıtım yapılandırmalarını hazırlamak.

## Katkı ve geliştirme notları

1. Depoyu klonlayın ve Flutter bağımlılıklarını yükleyin.
2. Supabase tablo, RLS, Storage ve Auth redirect ayarlarını hazırlayın.
3. Gizli yönetici bilgilerini istemciye eklemeden uygulama yapılandırmasını sağlayın.
4. Değişiklikleri küçük, özellik odaklı tutun; katmanlar arası yeni akışlarda mevcut Repository/UseCase/Controller bağlarını izleyin.
5. Değişiklik öncesi ve sonrası uygun analiz/cihaz doğrulamalarını çalıştırın.

## Ekran görüntüleri

Henüz depoda uygulama ekran görüntüsü bulunmadığından bu README'de temsili görsel kullanılmamıştır. Yayın öncesinde gerçek ekran görüntüleri bu bölüme eklenebilir.
