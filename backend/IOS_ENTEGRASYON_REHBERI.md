# 📱 iOS Uygulaması Entegrasyon Rehberi

## ⚠️ ÖNEMLİ: Backend ve iOS Uygulaması Ayrı Şeyler

- **Backend (Bu proje)**: Python/Flask - Sunucuda çalışır
- **iOS Uygulaması (Xcode)**: Swift - Telefonda çalışır
- iOS uygulaması backend'e HTTP istekleri gönderir

## 🎯 Doğru Yaklaşım

### Senaryo 1: Geliştirme Ortamı (Test için)

1. **Backend'i Mac'inizde çalıştırın:**
   ```bash
   cd /Users/eda/KozmetikIcerikAnalizi-backend
   source venv/bin/activate
   python app.py
   ```

2. **Mac'inizin IP adresini bulun:**
   ```bash
   ifconfig | grep "inet " | grep -v 127.0.0.1
   ```
   Örnek: `192.168.1.100`

3. **iOS uygulamanızda backend URL'ini ayarlayın:**
   ```swift
   // iOS uygulamanızda (Swift)
   let baseURL = "http://192.168.1.100:8000"
   ```

4. **ÖNEMLİ**: Mac ve iPhone aynı WiFi ağında olmalı!

### Senaryo 2: Production (Gerçek Kullanım)

Backend'i bir sunucuya deploy etmeniz gerekir:
- Heroku
- AWS
- DigitalOcean
- Railway
- vb.

## 📝 iOS Uygulamasında Kullanım

### Görsel Yükleme Örneği (Swift)

```swift
import UIKit

func uploadImage(image: UIImage) {
    guard let imageData = image.jpegData(compressionQuality: 0.8) else {
        print("Görsel dönüştürülemedi")
        return
    }
    
    // Backend URL'i (Mac'inizin IP'si)
    let url = URL(string: "http://192.168.1.100:8000/upload")!
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    
    // Multipart form-data oluştur
    let boundary = UUID().uuidString
    request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
    
    var body = Data()
    body.append("--\(boundary)\r\n".data(using: .utf8)!)
    body.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
    body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
    body.append(imageData)
    body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
    
    request.httpBody = body
    
    // İstek gönder
    URLSession.shared.dataTask(with: request) { data, response, error in
        if let error = error {
            print("Hata: \(error)")
            return
        }
        
        guard let data = data else { return }
        
        do {
            let result = try JSONDecoder().decode(AnalysisResult.self, from: data)
            print("Risk Skoru: \(result.risk_score)")
            print("Risk Etiketi: \(result.risk_label)")
            // Sonuçları UI'da göster
        } catch {
            print("JSON parse hatası: \(error)")
        }
    }.resume()
}

// Response modeli
struct AnalysisResult: Codable {
    let status: String
    let ocr_text: String?
    let total_ingredients: Int
    let risk_score: Int
    let risk_label: String
    let risk_ingredients: [String]
    let unknown_ingredients: [String]
}
```

## 🔧 Info.plist Ayarları (ÖNEMLİ!)

iOS uygulamanızın `Info.plist` dosyasına ekleyin:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

**VEYA** sadece belirli domain'e izin verin:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSExceptionDomains</key>
    <dict>
        <key>192.168.1.100</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <true/>
            <key>NSIncludesSubdomains</key>
            <true/>
        </dict>
    </dict>
</dict>
```

## ✅ Kontrol Listesi

- [ ] Backend Mac'te çalışıyor mu? (`python app.py`)
- [ ] Mac ve iPhone aynı WiFi ağında mı?
- [ ] Mac'in IP adresini doğru mu aldınız?
- [ ] iOS uygulamasında URL doğru mu?
- [ ] Info.plist'te HTTP izinleri var mı?
- [ ] iOS uygulamasında görsel seçme/yükleme kodu var mı?

## 🐛 Sorun Giderme

### "Could not connect to server" hatası:
- Mac ve iPhone aynı WiFi'de mi kontrol edin
- Mac'in firewall'u backend portunu engelliyor olabilir
- Backend çalışıyor mu kontrol edin: `curl http://localhost:8000/`

### "Network request failed" hatası:
- Info.plist ayarlarını kontrol edin
- HTTPS yerine HTTP kullanıyorsanız NSAppTransportSecurity gerekli

### Backend cevap vermiyor:
- Backend loglarını kontrol edin
- Port 8000 kullanımda mı kontrol edin: `lsof -i :8000`

## 🚀 Production için Öneriler

1. **Backend'i bir sunucuya deploy edin**
2. **HTTPS kullanın** (SSL sertifikası)
3. **Domain adı alın** (örn: `api.kozmetikanaliz.com`)
4. **iOS uygulamasında production URL'i kullanın**









