# Karakter Aynası Mobil Uygulaması

## 📱 Uygulama Hakkında

Karakter Aynası, kullanıcıların ön ve yan profilden fotoğraflar yükleyerek yapay zeka destekli karakter analizi almasını sağlayan mobil uygulamadır. Laravel API sunucusu ile entegre çalışır ve kullanıcı girişi, kayıt, analiz geçmişi, reklam izleyerek kredi kazanma ve uygulama içi satın alma gibi özellikler sunar.

## ✨ Özellikler

- 🔐 **Kullanıcı Yönetimi**: Güvenli giriş ve kayıt sistemi
- 📸 **Fotoğraf Analizi**: Ön ve yan profil fotoğrafları ile karakter analizi
- 🤖 **Yapay Zeka**: Laravel API ile entegre AI analiz sistemi
- 💰 **Kredi Sistemi**: Reklam izleyerek veya satın alarak kredi kazanma
- 📊 **Analiz Geçmişi**: Tüm analizlerinizi görüntüleme ve yönetme
- 🎨 **Modern UI/UX**: Material Design 3 ile gelişmiş kullanıcı deneyimi
- 📱 **Çoklu Platform**: Android ve iOS desteği

## 🚀 Kurulum

### Gereksinimler

- Flutter SDK 3.4.3 veya üzeri
- Dart SDK 3.4.3 veya üzeri
- Android Studio / Xcode (geliştirme için)
- Laravel API sunucusu (backend için)

### Adımlar

1. **Projeyi klonlayın**
   ```bash
   git clone <repository-url>
   cd karakteraynasimobil-main
   ```

2. **Bağımlılıkları yükleyin**
   ```bash
   flutter pub get
   ```

3. **API URL'lerini yapılandırın**
   `lib/core/constants/constants.dart` dosyasında API URL'lerini güncelleyin:
   ```dart
   const String baseUrl = 'https://your-api-domain.com/api';
   const String baseUrlWeb = 'https://your-api-domain.com';
   ```

4. **AdMob ID'lerini ekleyin**
   Canlı AdMob ID'lerinizi `constants.dart` dosyasına ekleyin:
   ```dart
   const String rewardedAdUnitIdAndroid = 'ca-app-pub-XXXXXXXXXXXXX/XXXXXXXXXX';
   const String rewardedAdUnitIdIOS = 'ca-app-pub-XXXXXXXXXXXXX/XXXXXXXXXX';
   ```

5. **Uygulamayı çalıştırın**
   ```bash
   flutter run
   ```

## 🏗️ Proje Yapısı

```
lib/
├── core/
│   ├── constants/
│   │   └── constants.dart          # Uygulama sabitleri
│   ├── theme/
│   │   └── app_theme.dart          # Tema ve stil tanımları
│   └── utils/
│       └── app_utils.dart          # Yardımcı fonksiyonlar
├── screens/
│   ├── login_screen.dart           # Giriş ekranı
│   ├── register_screen.dart        # Kayıt ekranı
│   ├── home_screen.dart            # Ana ekran
│   ├── analysis_screen.dart        # Analiz ekranı
│   ├── analysis_detail_screen.dart # Analiz detay ekranı
│   ├── history_screen.dart         # Geçmiş ekranı
│   └── store_screen.dart           # Mağaza ekranı
├── services/
│   └── api_service.dart            # API servis sınıfı
└── main.dart                       # Ana uygulama dosyası
```

## 🔧 Teknik Detaylar

### State Management
- **setState**: Basit durum yönetimi için kullanılıyor
- **FutureBuilder**: Asenkron veri yükleme için
- **IndexedStack**: Tab navigation için performanslı geçiş

### API Entegrasyonu
- **HTTP Client**: Singleton pattern ile optimize edilmiş
- **Timeout Management**: Bağlantı zaman aşımı yönetimi
- **Error Handling**: Kapsamlı hata yönetimi ve kullanıcı dostu mesajlar
- **Authentication**: JWT token tabanlı kimlik doğrulama

### UI/UX Özellikleri
- **Material Design 3**: Modern ve tutarlı tasarım
- **Responsive Design**: Farklı ekran boyutlarına uyum
- **Loading States**: Kullanıcı deneyimini iyileştiren yükleme göstergeleri
- **Error States**: Anlaşılır hata mesajları ve yeniden deneme seçenekleri

## 📋 Kullanım

### 1. Giriş/Kayıt
- Uygulamayı ilk açtığınızda giriş ekranı görünür
- Mevcut hesabınız varsa giriş yapın
- Hesabınız yoksa "Kayıt Ol" butonuna tıklayarak yeni hesap oluşturun

### 2. Fotoğraf Analizi
- Ana ekranda "Analiz Yap" sekmesine gidin
- "Önden Fotoğraf" ve "Yandan Fotoğraf" alanlarına fotoğraf ekleyin
- Kamera veya galeriden fotoğraf seçebilirsiniz
- "Analizi Başlat" butonuna tıklayın

### 3. Kredi Yönetimi
- Her analiz 1 kredi gerektirir
- Krediniz yoksa reklam izleyerek veya satın alarak kazanabilirsiniz
- "Geçmişim" sekmesinde tüm analizlerinizi görüntüleyebilirsiniz

### 4. Analiz Sonuçları
- Analiz tamamlandığında detay ekranına yönlendirilirsiniz
- Yapay zeka analiz sonucunu görüntüleyin
- Analiz edilen fotoğrafları inceleyin

## 🛠️ Geliştirme

### Kod Kalitesi
- **Null Safety**: Tam null safety desteği
- **Error Handling**: Kapsamlı hata yönetimi
- **Constants**: Magic number'ları önlemek için sabitler
- **Documentation**: Açıklayıcı yorumlar ve dokümantasyon

### Performans Optimizasyonları
- **Image Compression**: Fotoğraf boyutu optimizasyonu
- **Caching**: Ağ isteklerini minimize etme
- **Memory Management**: Timer ve resource cleanup
- **Widget Optimization**: Gereksiz rebuild'leri önleme

### Güvenlik
- **Input Validation**: Kullanıcı girdisi doğrulama
- **Secure Storage**: JWT token güvenli saklama
- **API Security**: HTTPS ve authentication
- **File Validation**: Dosya boyutu ve tip kontrolü

## 🚨 Bilinen Sorunlar ve Çözümler

### 1. Timer Memory Leak
**Sorun**: Reklam sonrası kredi güncelleme timer'ı düzgün dispose edilmiyordu.
**Çözüm**: Timer'ı state'de saklayıp dispose metodunda iptal ediyoruz.

### 2. Null Safety Issues
**Sorun**: Token kontrolünde null pointer exception riski vardı.
**Çözüm**: Güvenli null checking ve helper metodlar eklendi.

### 3. Error Handling
**Sorun**: Hata mesajları tutarsız ve kullanıcı dostu değildi.
**Çözüm**: Merkezi hata yönetimi ve kullanıcı dostu mesajlar eklendi.

### 4. UI Consistency
**Sorun**: Farklı ekranlarda tutarsız tasarım vardı.
**Çözüm**: Constants ve tema sistemi ile tutarlılık sağlandı.

## 🔮 Gelecek Geliştirmeler

### Kısa Vadeli
- [ ] Push notification desteği
- [ ] Offline mode
- [ ] Dark theme
- [ ] Çoklu dil desteği

### Orta Vadeli
- [ ] Provider/Riverpod state management
- [ ] Unit ve widget testleri
- [ ] CI/CD pipeline
- [ ] Performance monitoring

### Uzun Vadeli
- [ ] Web platform desteği
- [ ] Desktop platform desteği
- [ ] Advanced analytics
- [ ] Social features

## 📱 Platform Desteği

- ✅ **Android**: API level 21+ (Android 5.0+)
- ✅ **iOS**: iOS 12.0+
- 🔄 **Web**: Planlanıyor
- 🔄 **Desktop**: Planlanıyor

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Değişikliklerinizi commit edin (`git commit -m 'Add amazing feature'`)
4. Branch'inizi push edin (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Detaylar için `LICENSE` dosyasına bakın.

## 📞 İletişim

- **Geliştirici**: [Adınız]
- **E-posta**: [email@example.com]
- **Proje Linki**: [https://github.com/username/project]

## 🙏 Teşekkürler

- Flutter ekibine harika framework için
- Laravel ekibine güçlü backend için
- Tüm açık kaynak topluluğuna katkıları için

---

**Not**: Bu uygulama eğlence ve kişisel gelişim amaçlıdır. Analiz sonuçları bilimsel kesinlik taşımaz ve profesyonel bir değerlendirme olarak kabul edilmemelidir.
