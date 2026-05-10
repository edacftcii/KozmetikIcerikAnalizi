# 🚀 Xcode'da Hızlı Kurulum

## Adım 1: Dosyaları Xcode'a Kopyalayın

1. `IOS_ORNEK_KOD.swift` dosyasını Xcode projenize ekleyin:
   - Xcode'da projenize sağ tıklayın
   - "Add Files to [Proje Adı]..." seçin
   - `IOS_ORNEK_KOD.swift` dosyasını seçin
   - ✅ "Copy items if needed" işaretleyin
   - ✅ "Add to targets" işaretleyin

## Adım 2: Info.plist Ayarlarını Yapın

1. Xcode'da `Info.plist` dosyanızı açın
2. `Info.plist.ornek` dosyasındaki ayarları kopyalayın:
   - Kamera izni (`NSCameraUsageDescription`)
   - HTTP izinleri (`NSAppTransportSecurity`)

## Adım 3: Mac IP Adresini Ayarlayın

1. Terminal'de Mac'inizin IP'sini bulun:
   ```bash
   ifconfig | grep "inet " | grep -v 127.0.0.1
   ```
   
2. `IOS_ORNEK_KOD.swift` dosyasında şu satırı bulun:
   ```swift
   static let baseURL = "http://YOUR_MAC_IP:8000"
   ```
   
3. `YOUR_MAC_IP` yerine Mac'inizin IP'sini yazın. Örnek:
   ```swift
   static let baseURL = "http://192.168.1.100:8000"
   ```

## Adım 4: ViewController'ı Bağlayın

1. Storyboard'da ViewController oluşturun veya mevcut olanı kullanın
2. `IOS_ORNEK_KOD.swift` dosyasındaki `KozmetikAnalizViewController` sınıfını kullanın
3. IBOutlet'leri bağlayın:
   - `imageView` → UIImageView
   - `analizButton` → UIButton
   - `sonucLabel` → UILabel
   - `riskLabel` → UILabel
   - `loadingIndicator` → UIActivityIndicatorView
4. IBAction'ları bağlayın:
   - `gorselSecButtonTapped` → Görsel seç butonu
   - `analizButtonTapped` → Analiz et butonu

## Adım 5: Backend'i Çalıştırın

Terminal'de:
```bash
cd /Users/eda/KozmetikIcerikAnalizi-backend
source venv/bin/activate
python app.py
```

## Adım 6: Test Edin

1. Mac ve iPhone'u aynı WiFi'ye bağlayın
2. Xcode'dan uygulamayı telefona yükleyin
3. Uygulamayı açın
4. Görsel seç → Fotoğraf çek → Analiz et! 🎉

## ✅ Hazır!

Artık telefonunuzdan kozmetik ürünlerinin fotoğrafını çekip analiz yapabilirsiniz!









