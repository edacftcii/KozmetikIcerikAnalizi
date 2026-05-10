# 📱 iPhone Hotspot ile Çalıştırma Rehberi

## ✅ Adımlar

### 1️⃣ iPhone'unuzda Hotspot'u Açın

1. **Ayarlar** > **Kişisel Erişim Noktası**
2. Hotspot'u **Açın**
3. WiFi şifresini not edin

### 2️⃣ Mac'inizi iPhone Hotspot'una Bağlayın

1. Mac'inizde WiFi'yi açın
2. iPhone'unuzun hotspot adını bulun (genellikle "iPhone of [İsim]")
3. Şifre ile bağlanın

### 3️⃣ Mac'inizin IP Adresini Bulun

Terminal'de:
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

Hotspot'a bağlıyken genellikle şu formatta olur:
```
inet 172.20.10.X netmask 0xfffffff0 broadcast 172.20.10.15
```

**IP adresinizi not edin!** (Örnek: `172.20.10.2`)

### 4️⃣ iOS Kodunda IP Adresini Güncelleyin

`ContentView.swift` dosyasında:
```swift
static let baseURL = "http://172.20.10.2:8000" // Mac'inizin hotspot IP'si
```

### 5️⃣ Backend'i Mac'te Çalıştırın

Terminal'de:
```bash
cd /Users/eda/KozmetikIcerikAnalizi-backend
source venv/bin/activate
python app.py
```

### 6️⃣ Uygulamayı Telefonda Çalıştırın

- Xcode'dan uygulamayı telefona yükleyin
- Artık çalışıyor olmalı! 🎉

## ⚠️ ÖNEMLİ NOTLAR

- **Mac ve iPhone aynı hotspot'ta olmalı** (Mac hotspot'a bağlı, iPhone hotspot'u açık)
- **Hotspot IP adresi değişebilir** - her bağlantıda kontrol edin
- **Backend her zaman çalışır durumda olmalı**
- **Port 8000 açık olmalı**

## 🔄 IP Adresi Değişirse

Hotspot'a her bağlandığınızda IP adresi değişebilir. Her seferinde:
1. IP adresini kontrol edin
2. iOS kodunda güncelleyin
3. Projeyi yeniden derleyin

## ✅ Kontrol Listesi

- [ ] iPhone hotspot açık
- [ ] Mac hotspot'a bağlı
- [ ] Mac'in IP adresi bulundu
- [ ] iOS kodunda IP güncellendi
- [ ] Backend Mac'te çalışıyor
- [ ] Uygulama telefona yüklendi
- [ ] Test edildi ✅





