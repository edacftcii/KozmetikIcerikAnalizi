# 🔍 Mac IP Adresi Kontrol Rehberi

## Yöntem 1: Terminal ile (En Hızlı)

Terminal'i açın ve şu komutu çalıştırın:

```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

**Çıktı örneği:**
```
inet 192.168.1.36 netmask 0xffffff00 broadcast 192.168.1.255
```

**IP adresiniz:** `192.168.1.36` (ilk sayılar)

---

## Yöntem 2: System Preferences ile

1. **System Preferences** (Sistem Tercihleri) açın
2. **Network** (Ağ) seçin
3. Sol taraftan **WiFi** veya **Ethernet** seçin
4. Sağ tarafta **Status** (Durum) altında IP adresini göreceksiniz
5. **Advanced** (Gelişmiş) > **TCP/IP** sekmesinde de görebilirsiniz

---

## Yöntem 3: Terminal ile (Daha Detaylı)

```bash
ifconfig en0 | grep "inet "
```

veya

```bash
ipconfig getifaddr en0
```

---

## ⚠️ ÖNEMLİ: Hangi IP Adresini Kullanmalıyım?

WiFi kullanıyorsanız genellikle `en0` veya `en1` interface'inden gelen IP'yi kullanın.

**Örnek çıktı:**
```
inet 192.168.1.36 netmask 0xffffff00 broadcast 192.168.1.255
```

Bu durumda IP adresiniz: **192.168.1.36**

---

## 📱 iOS Kodunda IP Adresini Güncelleme

1. Xcode'da projenizi açın
2. `KozmetikAnalizService.swift` dosyasını açın
3. Şu satırı bulun:

```swift
static let baseURL = "http://192.168.1.36:8000"
```

4. `192.168.1.36` kısmını Mac'inizin gerçek IP adresi ile değiştirin:

```swift
static let baseURL = "http://YENİ_IP_ADRESİ:8000"
```

**Örnek:**
```swift
static let baseURL = "http://192.168.1.100:8000"
```

5. Projeyi yeniden derleyin (Cmd+B)
6. Uygulamayı telefona yükleyin

---

## ✅ IP Adresini Doğrulama

### Mac'ten Test:

Terminal'de:
```bash
curl http://192.168.1.36:8000/
```

**Başarılı cevap:**
```json
{"status":"ok","message":"Kozmetik İçerik Analizi Backend çalışıyor"}
```

### iPhone'dan Test:

1. iPhone'unuzu Mac ile **aynı WiFi'ye** bağlayın
2. Safari'de şu adresi açın:
   ```
   http://192.168.1.36:8000/
   ```
3. JSON cevabı görürseniz bağlantı çalışıyor demektir!

---

## 🔄 IP Adresi Değişirse Ne Yapmalıyım?

WiFi'ye her bağlandığınızda IP adresi değişebilir. Her seferinde:

1. IP adresini kontrol edin (yukarıdaki yöntemlerle)
2. iOS kodundaki IP'yi güncelleyin
3. Projeyi yeniden derleyin

---

## 💡 İpucu: IP Adresini Sabitlemek

Mac'inizin IP adresini sabitlemek için:

1. System Preferences > Network
2. WiFi veya Ethernet seçin
3. Advanced > TCP/IP
4. "Configure IPv4" kısmını "Manually" (Manuel) yapın
5. IP adresini manuel olarak girin (örn: 192.168.1.100)
6. Apply (Uygula)

**Not:** Router'ınızın DHCP ayarlarına göre değişebilir.

---

## 🐛 Sorun Giderme

### "Connection refused" hatası:
- Backend çalışıyor mu kontrol edin
- Port 8000 açık mı kontrol edin

### "Network is unreachable" hatası:
- Mac ve iPhone aynı WiFi'de mi?
- IP adresi doğru mu?

### IP adresi bulamıyorum:
- WiFi'ye bağlı olduğunuzdan emin olun
- `ifconfig` komutunun tüm çıktısını kontrol edin








