# ⏱️ Timeout Hatası - Sorun Giderme Rehberi

## 🔍 Timeout Hatası Neden Olur?

1. **OCR işlemi uzun sürüyor** (EasyOCR ilk kullanımda model yükler)
2. **Backend çalışmıyor**
3. **Mac ve iPhone aynı WiFi'de değil**
4. **IP adresi yanlış**
5. **Firewall engelliyor**

## ✅ Yapılan Düzeltmeler

✅ Timeout süresi **120 saniye** (2 dakika) olarak artırıldı
✅ URLSession configuration özelleştirildi
✅ Daha iyi hata mesajları eklendi

## 🔧 Adım Adım Kontrol

### 1️⃣ Backend Çalışıyor mu?

Terminal'de kontrol edin:
```bash
cd /Users/eda/KozmetikIcerikAnalizi-backend
source venv/bin/activate
python app.py
```

Şunu görmelisiniz:
```
🔥 BU APP.PY DOSYASI ÇALIŞIYOR 🔥
 * Running on http://0.0.0.0:8000
```

### 2️⃣ Mac ve iPhone Aynı WiFi'de mi?

- **Mac**: System Preferences > Network > WiFi
- **iPhone**: Settings > WiFi
- **Aynı ağda olduklarından emin olun!**

### 3️⃣ Mac'in IP Adresini Kontrol Edin

Terminal'de:
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

Çıktı örneği:
```
inet 192.168.1.36 netmask 0xffffff00 broadcast 192.168.1.255
```

**IP adresini not edin!**

### 4️⃣ iOS Kodunda IP Adresini Güncelleyin

`KozmetikAnalizService.swift` dosyasında:
```swift
static let baseURL = "http://192.168.1.36:8000" // Mac'inizin IP'sini yazın
```

### 5️⃣ Firewall Kontrolü

Mac'te:
- System Preferences > Security & Privacy > Firewall
- Firewall'u geçici olarak kapatın veya port 8000'i açın

### 6️⃣ Backend'i Test Edin

Terminal'de (backend çalışırken):
```bash
curl http://localhost:8000/
```

Cevap alırsanız backend çalışıyor demektir.

iPhone'dan test etmek için:
- Safari'de `http://192.168.1.36:8000/` adresini açın
- Cevap alırsanız bağlantı çalışıyor demektir

## 🐛 Hala Timeout Alıyorsanız

### OCR İşlemi Çok Uzun Sürüyor

EasyOCR ilk kullanımda model dosyalarını indirir ve bu uzun sürebilir. İlk analiz 2-3 dakika sürebilir.

**Çözüm:**
1. İlk analizi bekleyin (model indiriliyor)
2. İkinci analiz çok daha hızlı olacak

### Backend Loglarını Kontrol Edin

Terminal'de backend çalışırken hata mesajları görünecek. Hata varsa paylaşın.

### Alternatif: Görsel Boyutunu Küçültün

Büyük görseller uzun sürebilir. iOS kodunda görsel sıkıştırma zaten var ama daha da küçültebilirsiniz:

`KozmetikAnalizService.swift` dosyasında:
```swift
// Mevcut: compressionQuality: 0.8
// Daha küçük için: compressionQuality: 0.5
guard let imageData = image.jpegData(compressionQuality: 0.5) else {
```

## 📱 Test Adımları

1. ✅ Backend çalışıyor mu?
2. ✅ Mac ve iPhone aynı WiFi'de mi?
3. ✅ IP adresi doğru mu?
4. ✅ Firewall kapalı mı?
5. ✅ iOS uygulamasını yeniden derleyin (Xcode'da Clean Build)
6. ✅ Uygulamayı kapatıp tekrar açın
7. ✅ Fotoğraf çekip analiz edin

## 💡 İpuçları

- **İlk analiz uzun sürebilir** (EasyOCR model yükleme)
- **İkinci analiz çok daha hızlı** olacak
- **Backend loglarını izleyin** (Terminal'de)
- **WiFi bağlantısını kontrol edin**

## 🆘 Hala Çalışmıyorsa

1. Backend loglarını paylaşın
2. iOS uygulamasındaki hata mesajını paylaşın
3. Mac ve iPhone'un aynı WiFi'de olduğunu doğrulayın
4. IP adresini tekrar kontrol edin








