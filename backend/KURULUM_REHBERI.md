# 🚀 Kurulum ve Çalıştırma Rehberi

## Adım 1: Terminal Açın ve Proje Klasörüne Gidin

```bash
cd /Users/eda/KozmetikIcerikAnalizi-backend
```

## Adım 2: Virtual Environment'ı Aktif Edin

```bash
source venv/bin/activate
```

Başarılı olduysa terminalinizde `(venv)` yazısını göreceksiniz.

## Adım 3: OCR Kütüphanesini Kurun

**Seçenek 1: EasyOCR (Önerilen - Daha iyi Türkçe desteği)**

```bash
pip install easyocr
```

**Seçenek 2: Pytesseract (Alternatif)**

```bash
pip install pytesseract pillow
```

**Not:** Pytesseract kullanıyorsanız, sisteminize Tesseract OCR'ı da kurmanız gerekebilir:
- macOS: `brew install tesseract tesseract-lang`
- Linux: `sudo apt-get install tesseract-ocr tesseract-ocr-tur`

## Adım 4: Gerekli Diğer Paketleri Kontrol Edin

```bash
pip install -r requirements.txt
```

## Adım 5: Backend'i Başlatın

```bash
python app.py
```

Başarılı olduysa şu mesajı göreceksiniz:
```
🔥 BU APP.PY DOSYASI ÇALIŞIYOR 🔥
 * Running on http://0.0.0.0:8000
```

## Adım 6: Test Edin

Backend çalışırken, başka bir terminal açın ve test edin:

```bash
# Ana sayfa testi
curl http://localhost:8000/

# Görsel yükleme testi (örnek)
curl -X POST -F "image=@/path/to/your/image.jpg" http://localhost:8000/upload
```

## 🔧 Sorun Giderme

### "OCR kütüphanesi bulunamadı" hatası alıyorsanız:
- Adım 3'ü tekrar kontrol edin
- `pip list | grep easyocr` veya `pip list | grep pytesseract` ile kurulumu doğrulayın

### "Port 8000 zaten kullanılıyor" hatası:
- Portu değiştirin: `app.py` dosyasında son satırda `port=8000` yerine `port=8001` yazın

### Backend çalışmıyor:
- Virtual environment'ın aktif olduğundan emin olun
- `python app.py` yerine `python3 app.py` deneyin

## 📝 API Endpoint'leri

1. **GET /** - Ana sayfa (backend çalışıyor mu kontrol)
2. **POST /upload** - Görsel yükleme ve analiz
   - Form-data ile `image` key'i ile görsel gönderin
3. **POST /analyze** - OCR metni ile analiz
   - JSON ile `{"ocr_text": "..."}` gönderin

## ✅ Başarı Kontrolü

Backend başarıyla çalışıyorsa:
- Terminal'de "Running on http://0.0.0.0:8000" mesajını görürsünüz
- Frontend'den görsel yüklediğinizde analiz sonuçları döner
- Hata mesajları yerine JSON response alırsınız










