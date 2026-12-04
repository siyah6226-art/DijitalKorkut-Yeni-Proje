# Dijital Korkut Hikâyeleri — güncellenmiş Flutter kaynak projesi

Bu klasör bir Flutter kaynak projesidir; doğrudan kurulabilir APK değildir.

## İçerik
- `assets/images/logo.png`: uygulamanın ana ekranında kullanılan logo ve telefon uygulama simgesi kaynağı.
- `assets/books/kitap1.pdf` ... `kitap6.pdf`: altı ayrı PDF kitap.
- `assets/videos/tanitimvideo.mp4`: tanıtım videosu.
- 16 Wordwall etkinliği; hikâyelere göre gruplandırılmıştır.
- PDF sayfa ilerlemesi her kitap için ayrı kaydedilir.
- Etkinlikler harici tarayıcıda açılır; kullanıcı bitirdikten sonra uygulamaya dönüp “Tamamladım” seçerek puan alır.
- Başarılarım sayfası: puan, kitap/etkinlik ilerlemesi, rozetler, günlük hedefler ve seri.
- Altı kitabın tamamı okunduğunda kişiselleştirilmiş tarihli sertifika PDF olarak oluşturulabilir/yazdırılabilir.
- Puanlar ve ilerleme SharedPreferences ile cihazda saklanır. Uygulama kaldırılırsa yerel kayıtlar silinebilir.

## Puanlama
- Her kitap ilk kez tamamen okunduğunda 100 puan.
- 2, 4 ve 6 kitap tamamlandığında sırasıyla +100, +150 ve +200 bonus.
- Her Wordwall etkinliği uygulamada ilk kez tamamlandı olarak işaretlendiğinde 25 puan.
- 4, 8, 12 ve 16 etkinlikte sırasıyla +50, +100, +150 ve +200 bonus.
- Günlük hedef: 5 PDF sayfası ve 1 etkinlik. İkisi de aynı gün tamamlanınca günlük seri ilerler; her 3 günlük seri için +15 puan.
- Aynı kitap veya etkinlik için puan ikinci kez verilmez.

## Android APK'yı GitHub Actions ile oluşturma
1. Proje dosyalarını GitHub deposuna yükleyin.
2. GitHub'da **Actions** sekmesini açın.
3. **Android APK Olustur** iş akışını seçin.
4. **Run workflow** düğmesine basın.
5. İşlem yeşil tikle tamamlanınca çalışmanın altındaki **Artifacts** bölümünden `DijitalKorkut-APK` dosyasını indirin.
6. ZIP dosyasını açıp `app-release.apk` dosyasını Android telefona yükleyin.

İş akışı, Flutter Android klasörünü oluşturur, paketleri kurar, `assets/images/logo.png` dosyasından uygulama simgesini üretir ve APK'yı derler.

## Yerel derleme
Flutter SDK kurulu bilgisayarda proje klasöründe:
```bash
flutter create --platforms=android .
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release
```

iOS klasörünü oluşturmak için macOS üzerinde:
```bash
flutter create --platforms=ios .
flutter pub get
dart run flutter_launcher_icons
flutter build ios
```
iOS derleme ve dağıtım için macOS, Xcode ve Apple imzalama ayarları gerekir.

## Önemli teknik notlar
- Wordwall etkinliklerinin gerçekten bitip bitmediğini uygulama otomatik olarak doğrulayamaz. Puan, kullanıcının Wordwall'dan döndükten sonra “Tamamladım” seçmesine bağlıdır.
- Kitap tamamlanması, PDF'nin tüm sayfalarının en az bir kez açılmış olmasıyla hesaplanır. Yalnızca son sayfaya atlamak tamamlanma sayılmaz.
- Puan ve okuma verileri cihazda tutulur; hesap veya bulut eşitlemesi yoktur.
- Logo uygulama açılışında ana sayfanın sol üstünde de gösterilir.
- Bu teslimde Flutter SDK/Android SDK bulunmadığından APK derlemesi ve gerçek cihaz testi yapılamadı. İlk GitHub Actions çalıştırması derlemeyi doğrulamalıdır.
