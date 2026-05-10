# 📱 Telefonda Kozmetik Analizi - Adım Adım Rehber

## 🎯 Hedef
Telefonunuzdan kozmetik ürününün fotoğrafını çekip, içerik analizi yapmak.

## ✅ Yapılacaklar

### 1️⃣ Backend'i Mac'inizde Çalıştırın

Terminal açın ve şu komutları çalıştırın:

```bash
cd /Users/eda/KozmetikIcerikAnalizi-backend
source venv/bin/activate
python app.py
```

Başarılı olduysa şunu göreceksiniz:
```
🔥 BU APP.PY DOSYASI ÇALIŞIYOR 🔥
 * Running on http://0.0.0.0:8000
```

**⚠️ Backend'i kapatmayın!** Telefonunuzdan erişebilmek için çalışır durumda olmalı.

---

### 2️⃣ Mac'inizin IP Adresini Bulun

Yeni bir Terminal penceresi açın ve şu komutu çalıştırın:

```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

Çıktı şuna benzer olacak:
```
inet 192.168.1.100 netmask 0xffffff00 broadcast 192.168.1.255
```

**IP adresinizi not edin!** (Örnek: `192.168.1.100`)

---

### 3️⃣ iOS Uygulamanızı Hazırlayın

#### A) Info.plist Ayarları

Xcode'da iOS projenizin `Info.plist` dosyasını açın ve şunu ekleyin:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSExceptionDomains</key>
    <dict>
        <key>192.168.1.100</key>  <!-- Mac'inizin IP'sini yazın -->
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <true/>
            <key>NSIncludesSubdomains</key>
            <true/>
        </dict>
    </dict>
</dict>
```

**VEYA** geliştirme için tüm HTTP'lere izin verin (sadece test için):

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

#### B) Kamera İzni

`Info.plist`'e kamera izni ekleyin:

```xml
<key>NSCameraUsageDescription</key>
<string>Kozmetik ürünlerinin fotoğrafını çekmek için kamera erişimi gerekiyor</string>
```

#### C) Backend URL'ini Ayarlayın

`IOS_ORNEK_KOD.swift` dosyasındaki şu satırı bulun:

```swift
static let baseURL = "http://192.168.1.XXX:8000"
```

`XXX` yerine Mac'inizin IP adresini yazın. Örnek:

```swift
static let baseURL = "http://192.168.1.100:8000"
```

#### D) Kodları Xcode'a Kopyalayın

`IOS_ORNEK_KOD.swift` dosyasındaki kodları Xcode projenize ekleyin:
- `KozmetikAnalizService` sınıfını ekleyin
- `KozmetikAnalizViewController` örneğini kullanın veya kendi ViewController'ınıza adapte edin

---

### 4️⃣ Mac ve iPhone'u Aynı WiFi'ye Bağlayın

**ÇOK ÖNEMLİ:** Mac ve iPhone aynı WiFi ağında olmalı!

- Mac: WiFi'ye bağlı
- iPhone: Aynı WiFi'ye bağlı

---

### 5️⃣ iOS Uygulamasını Telefona Yükleyin

1. iPhone'unuzu USB ile Mac'e bağlayın
2. Xcode'da üst kısımdan cihazınızı seçin
3. ▶️ (Play) butonuna basın
4. Uygulama telefonunuza yüklenecek

---

### 6️⃣ Test Edin

1. **Backend bağlantısını test edin:**
   - Uygulamayı açın
   - Backend bağlantı testi otomatik çalışacak
   - Başarılı mesajı görürseniz hazırsınız!

2. **Fotoğraf çekip analiz edin:**
   - Uygulamada "Görsel Seç" butonuna basın
   - Kameradan kozmetik ürününün fotoğrafını çekin
   - "Analiz Et" butonuna basın
   - Sonuçları görün! 🎉

---

## 🔧 Sorun Giderme

### ❌ "Backend bağlantı hatası" alıyorsanız:

1. **Backend çalışıyor mu?**
   ```bash
   curl http://localhost:8000/
   ```
   Cevap alırsanız çalışıyor demektir.

2. **Mac ve iPhone aynı WiFi'de mi?**
   - Mac: System Preferences > Network > WiFi
   - iPhone: Settings > WiFi
   - Aynı ağda olduklarından emin olun

3. **IP adresi doğru mu?**
   - Mac'in IP'sini tekrar kontrol edin
   - iOS kodundaki URL'i kontrol edin

4. **Firewall engelliyor olabilir:**
   - Mac: System Preferences > Security & Privacy > Firewall
   - Backend portunu (8000) açın veya firewall'u geçici kapatın

### ❌ "Görsel yüklenemedi" hatası:

1. **Info.plist ayarlarını kontrol edin**
2. **Kamera izni verildi mi?**
3. **Backend loglarını kontrol edin** (Terminal'de hata mesajları görünür)

### ❌ "OCR hatası" alıyorsanız:

1. **Backend'de easyocr kurulu mu?**
   ```bash
   source venv/bin/activate
   pip list | grep easyocr
   ```

2. **Backend loglarını kontrol edin**
   - Terminal'de hata mesajları görünecek

---

## 📝 Özet Checklist

- [ ] Backend Mac'te çalışıyor (`python app.py`)
- [ ] Mac'in IP adresini buldum ve not ettim
- [ ] Info.plist'te HTTP izinleri var
- [ ] Info.plist'te kamera izni var
- [ ] iOS kodunda backend URL'i doğru (Mac'in IP'si)
- [ ] Mac ve iPhone aynı WiFi'de
- [ ] iOS uygulaması telefona yüklendi
- [ ] Backend bağlantı testi başarılı
- [ ] Fotoğraf çekip analiz yapabiliyorum ✅

---

## 🎉 Başarı!

Artık telefonunuzdan kozmetik ürünlerinin fotoğrafını çekip, içerik analizi yapabilirsiniz!

**Akış:**
1. 📸 Fotoğraf çek
2. 📤 Backend'e gönder
3. 🔍 OCR yapılır
4. ⚠️ Risk analizi yapılır
5. 📊 Sonuçları gör!









