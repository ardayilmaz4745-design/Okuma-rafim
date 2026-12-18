# Okuma Rafım

**Mobil Uygulama Geliştirme Dersi** kapsamında Flutter ile geliştirilmiş kişisel kitap keşif ve okuma takip uygulaması.

## Özellikler

1. **Giriş / Kayıt Ekranı:** `Form`, `TextFormField` doğrulamaları (e-posta biçimi, en az 8 karakter parola), aylık okuma hedefi (`DropdownButton`), koşul onayı (`Checkbox`), `SnackBar` geri bildirimleri ve Firebase Authentication entegrasyonu.
2. **Keşfet (Ana Sayfa):** Open Library REST API (`http` GET) ile dinamik kitap listesi, başlık/yazar araması, tür filtreleme (`FilterChip`), yükleniyor ve hata durumları, duyarlı `ListView.builder` / `GridView.builder` düzeni.
3. **Kitap Detay Ekranı:** `Navigator.push` / `Navigator.pop` ile model aktarımı, kapak görseli, sayfa sayısı, tür, açıklama ve anında güncellenen **Rafıma Ekle** butonu.
4. **Rafım Ekranı:** Kullanıcı hesabına özel saklanan raf listesi, okuma durumu seçimi (`Okunacak` / `Okunuyor` / `Okundu`), sayfa ilerlemesi (`Slider` ve adım butonları) ve boş raf durumu.
5. **Profil / Ayarlar ve Okuma İstatistikleri:** Kullanıcı bilgileri, toplam okunan kitap/sayfa sayısı, aylık okuma hedefi ilerleme göstergesi, kalıcı koyu tema anahtarı (`Switch`) ve çıkış işlemi.
6. **Çevrimdışı Font ve Özgün İkon:** `Nunito` ve `Merriweather` fontları uygulama paketine gömülü (`assets/google_fonts/`) olarak gelir; internet bağlantısı olmadan da aynı tipografi korunur. Android uyarlanabilir (adaptive) uygulama ikonu dahildir.

## Klasör Yapısı

```text
lib/
├── config/      # Uygulama sabitleri
├── models/      # Kitap (fromJson), RafKaydi, KullaniciProfil
├── screens/     # 5 zorunlu ekran + Okuma İstatistikleri ekranı
├── services/    # REST API, SharedPreferences, Firebase Auth/Firestore
├── theme/       # Özgün "Sıcak Kütüphane" açık ve koyu tema
└── widgets/     # Yeniden kullanılabilir kart ve durum bileşenleri
```

## Kurulum

1. Bağımlılıkları yükleyin:
   ```bash
   flutter pub get
   ```
2. Firebase Authentication kullanmak için kendi Firebase projenizden aldığınız `google-services.json` dosyasını `android/app/google-services.json` konumuna yerleştirin (örnek yapı için `android/app/google-services.json.example` dosyasına bakın).
3. Testleri çalıştırın:
   ```bash
   flutter test
   ```
4. Release APK oluşturun:
   ```bash
   flutter build apk --release
   ```
