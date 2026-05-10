from flask import Flask, jsonify, request
from flask_cors import CORS
import pandas as pd
import re
import os
from werkzeug.utils import secure_filename
import traceback
print("🔥 BU APP.PY DOSYASI ÇALIŞIYOR 🔥")

app = Flask(__name__)
CORS(app)

# Görsel yükleme için izin verilen dosya uzantıları
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp'}
UPLOAD_FOLDER = 'uploads'
os.makedirs(UPLOAD_FOLDER, exist_ok=True)

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

# =====================================
# VERİ SETLERİNİ YÜKLE
# =====================================

chemicals_df = pd.read_csv("data/chemicals.csv")

# Riskli kimyasal isimleri
risk_chemicals = set(
    chemicals_df["ChemicalName"]
    .dropna()
    .str.lower()
    .str.strip()
)

# =====================================
# OCR READER (Global - Tek sefer yükle)
# =====================================
ocr_reader = None

def get_ocr_reader():
    """OCR reader'ı lazy load et - ilk kullanımda yükle"""
    global ocr_reader
    if ocr_reader is None:
        try:
            import easyocr
            print("🔄 EasyOCR model yükleniyor... (Bu işlem birkaç dakika sürebilir)")
            ocr_reader = easyocr.Reader(['en', 'tr'], gpu=False, verbose=False)
            print("✅ EasyOCR model yüklendi!")
        except ImportError:
            ocr_reader = "pytesseract"  # Fallback için işaret
    return ocr_reader

# =====================================
# YARDIMCI FONKSİYONLAR
# =====================================

def extract_ingredients_from_ocr(text):
    """
    OCR metninden INCI / ingredient benzeri ifadeleri ayıklar
    Geliştirilmiş versiyon - daha esnek parsing
    """
    if not text or len(text.strip()) == 0:
        return []
    
    # Debug: OCR metnini logla
    print(f"📝 OCR Metni (ilk 500 karakter): {text[:500]}")
    
    ingredients = set()
    
    # Metni normalize et
    text_clean = text.replace('\n', ' ').replace('\r', ' ')
    # Birden fazla boşluğu tek boşluğa çevir
    text_clean = ' '.join(text_clean.split())
    
    # Yöntem 1: Virgül, noktalı virgül, ve slash ile ayrılmış ingredient'ler
    # Tüm ayırıcıları kullan
    separators = [',', ';', ' / ', ' /', '/ ', '|', '•']
    
    for sep in separators:
        parts = text_clean.split(sep)
        for part in parts:
            part = part.strip()
            
            # Temel kontroller
            if len(part) < 2:
                continue
            if len(part) > 100:
                continue
            
            # Sadece sayı veya özel karakter içeriyorsa at
            if not re.search(r'[A-Za-z]', part):
                continue
            
            # URL, email, telefon numarası vs at
            if any(x in part.lower() for x in ['www', 'http', '@', 'tel:', 'fax:', 'faks:']):
                continue
            
            # Sayılar içeren kısımları daha az agresif temizle
            # Sadece başta veya sonda olan sayıları temizle (örn: "5% Solution" → "Solution")
            part = re.sub(r'^\d+\s*%?\s*-?\s*', '', part)  # Başta sayı
            part = re.sub(r'\s*\d+\s*%?\s*$', '', part)    # Sonda sayı
            part = part.strip()
            
            # Parantez içindeki açıklamaları temizle (ama ingredient ismini koru)
            part = re.sub(r'\([^)]*\)', '', part)
            part = part.strip()
            
            # Çift boşlukları temizle
            part = ' '.join(part.split())
            
            # Ingredient kontrolü: En az 2 harf içermeli
            if len(part) >= 2 and len(part) <= 80:
                # Büyük harfle başlıyor veya tümü büyük harf (genelde ingredient formatı)
                if (part[0].isupper() or part.isupper() or 
                    any(c.isupper() for c in part)) and re.search(r'[A-Za-z]{2,}', part):
                    ingredients.add(part)
    
    # Yöntem 2: Satır satır kontrol (tek satırlık ingredient'ler için)
    lines = text.split('\n')
    for line in lines:
        line = line.strip()
        
        if len(line) < 2 or len(line) > 100:
            continue
        
        # Sadece sayı veya özel karakter içeriyorsa at
        if not re.search(r'[A-Za-z]', line):
            continue
        
        # URL, link vs at
        if any(x in line.lower() for x in ['www', 'http', '@', 'tel:', 'fax:']):
            continue
        
        # Eğer virgül veya noktalı virgül yoksa ve kısa bir kelime grubuysa
        if ',' not in line and ';' not in line:
            # Büyük harfle başlıyor ve 2-5 kelime içeriyorsa
            words = line.split()
            if line[0].isupper() and 1 <= len(words) <= 5:
                # Çok fazla sayı içermiyorsa
                if len(re.findall(r'\d', line)) < 5:
                    cleaned = ' '.join(words)
                    if 2 <= len(cleaned) <= 80:
                        ingredients.add(cleaned)
    
    # Son temizlik: Çok sayı içeren ama ingredient olmayan şeyleri temizle
    final_ingredients = []
    for ing in ingredients:
        # Sadece sayı içeriyorsa at
        if re.match(r'^\d+[\s\d\-\.]*$', ing):
            continue
        # Çok fazla sayı içeriyorsa (telefon, kod vs) at - ama ingredient'lerde de sayı olabilir
        # Sadece çok fazla olanları at (örn: "2024-01-15" gibi)
        numbers = re.findall(r'\d+', ing)
        if len(numbers) > 3 and len(''.join(numbers)) > 8:
            continue
        # Ingredient isimleri genelde 2-80 karakter arası
        if 2 <= len(ing) <= 80:
            final_ingredients.append(ing)
    
    # Debug: Bulunan ingredient'leri logla
    print(f"✅ Bulunan ingredient sayısı: {len(final_ingredients)}")
    if final_ingredients:
        print(f"📋 Tüm ingredient'ler: {final_ingredients}")
    
    return final_ingredients


def get_risk_label(risk_score):
    if risk_score <= 20:
        return "Low Risk"
    elif risk_score <= 50:
        return "Medium Risk"
    else:
        return "High Risk"


# =====================================
# ANA SAYFA
# =====================================
@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "status": "ok",
        "message": "Kozmetik İçerik Analizi Backend çalışıyor"
    })


# =====================================
# GÖRSEL YÜKLEME VE OCR ENDPOINT
# =====================================
@app.route("/upload", methods=["POST"])
def upload_image():
    try:
        # Görsel dosyası kontrolü
        if 'image' not in request.files:
            return jsonify({"error": "Görsel dosyası bulunamadı. 'image' key'i ile gönderin."}), 400
        
        file = request.files['image']
        
        if file.filename == '':
            return jsonify({"error": "Dosya seçilmedi"}), 400
        
        if not allowed_file(file.filename):
            return jsonify({"error": f"İzin verilmeyen dosya tipi. İzin verilenler: {', '.join(ALLOWED_EXTENSIONS)}"}), 400
        
        # Dosyayı kaydet
        filename = secure_filename(file.filename)
        filepath = os.path.join(UPLOAD_FOLDER, filename)
        file.save(filepath)
        
        # OCR işlemi (Optimize edilmiş - Reader tek sefer yüklenir)
        try:
            reader = get_ocr_reader()
            
            if reader == "pytesseract":
                # Pytesseract fallback
                try:
                    import pytesseract
                    from PIL import Image
                    img = Image.open(filepath)
                    ocr_text = pytesseract.image_to_string(img, lang='eng+tur')
                except ImportError:
                    os.remove(filepath)
                    return jsonify({
                        "error": "OCR kütüphanesi bulunamadı.",
                        "ocr_text": None
                    }), 500
            else:
                # EasyOCR kullan (çok daha hızlı - reader zaten yüklü)
                ocr_results = reader.readtext(filepath, detail=0)  # detail=0 daha hızlı
                ocr_text = ' '.join(ocr_results)
                
        except Exception as e:
            os.remove(filepath)
            return jsonify({
                "error": f"OCR işlemi başarısız: {str(e)}",
                "ocr_text": None
            }), 500
        
        # Geçici dosyayı sil
        os.remove(filepath)
        
        # OCR metninden ingredient çıkar ve analiz et
        ingredients = extract_ingredients_from_ocr(ocr_text)
        
        risk_ingredients = []
        safe_ingredients = []
        unknown_ingredients = []
        
        # Chemical dataset ile eşleştir - her ingredient için detaylı bilgi
        ingredients_with_status = []
        
        print(f"🔍 Eşleştirme başlıyor. Toplam ingredient: {len(ingredients)}")
        print(f"📊 Riskli kimyasal sayısı (database): {len(risk_chemicals)}")
        
        for ing in ingredients:
            # Normalize et: lowercase, strip, boşlukları normalize et
            ing_clean = ' '.join(ing.lower().strip().split())
            
            # Özel karakterleri normalize et
            ing_clean = ing_clean.replace(';', '').replace(',', '').strip()
            
            # Exact match denemesi
            is_risky = False
            
            # Yöntem 1: Exact match
            if ing_clean in risk_chemicals:
                is_risky = True
                print(f"✅ EŞLEŞME: '{ing}' → '{ing_clean}' (exact match)")
            else:
                # Yöntem 2: Partial match (ingredient database'deki bir ismin içinde geçiyorsa)
                for chem in risk_chemicals:
                    if ing_clean in chem or chem in ing_clean:
                        # Minimum 3 karakter eşleşme kontrolü
                        if len(ing_clean) >= 3 and len(chem) >= 3:
                            is_risky = True
                            print(f"✅ EŞLEŞME: '{ing}' → '{ing_clean}' (partial match with '{chem}')")
                            break
                
                # Yöntem 3: Kelime bazlı eşleştirme (birden fazla kelime içeriyorsa)
                if not is_risky:
                    ing_words = set(ing_clean.split())
                    for chem in risk_chemicals:
                        chem_words = set(chem.split())
                        # En az 2 kelime eşleşiyorsa
                        common_words = ing_words.intersection(chem_words)
                        if len(common_words) >= 2 and all(len(w) >= 3 for w in common_words):
                            is_risky = True
                            print(f"✅ EŞLEŞME: '{ing}' → '{ing_clean}' (word match with '{chem}')")
                            break
            
            if is_risky:
                risk_ingredients.append(ing)
                ingredients_with_status.append({
                    "name": ing,
                    "status": "riskli"
                })
            else:
                safe_ingredients.append(ing)
                ingredients_with_status.append({
                    "name": ing,
                    "status": "güvenli"
                })
                unknown_ingredients.append(ing)  # Geriye dönük uyumluluk için
        
        print(f"📊 Sonuç: {len(risk_ingredients)} riskli, {len(safe_ingredients)} güvenli")
        
        total = len(ingredients)
        risk_score = int((len(risk_ingredients) / total) * 100) if total > 0 else 0
        risk_label = get_risk_label(risk_score)
        
        return jsonify({
            "status": "success",
            "ocr_text": ocr_text,
            "total_ingredients": total,
            "risk_score": risk_score,
            "risk_label": risk_label,
            "risk_ingredients": risk_ingredients,
            "safe_ingredients": safe_ingredients,
            "unknown_ingredients": unknown_ingredients,
            "ingredients_with_status": ingredients_with_status  # Yeni: Her ingredient için status
        })
        
    except Exception as e:
        error_msg = str(e)
        traceback.print_exc()
        return jsonify({
            "error": f"Görsel işleme hatası: {error_msg}",
            "traceback": traceback.format_exc() if app.debug else None
        }), 500


# =====================================
# ANALİZ ENDPOINT (OCR metni ile)
# =====================================
@app.route("/analyze", methods=["POST"])
def analyze():
    try:
        # Hem JSON hem de form-data desteği
        if request.is_json:
            data = request.get_json()
        else:
            data = request.form.to_dict()
            # Eğer form-data'da ocr_text varsa, onu kullan
            if 'ocr_text' in data:
                pass  # data zaten doğru
            else:
                return jsonify({"error": "ocr_text bulunamadı. JSON veya form-data ile 'ocr_text' gönderin."}), 400
        
        if not data or "ocr_text" not in data:
            return jsonify({"error": "ocr_text bulunamadı"}), 400

        ocr_text = data["ocr_text"]

        # OCR metninden ingredient çıkar
        ingredients = extract_ingredients_from_ocr(ocr_text)

        risk_ingredients = []
        safe_ingredients = []
        unknown_ingredients = []
        
        # Chemical dataset ile eşleştir - her ingredient için detaylı bilgi
        ingredients_with_status = []

        for ing in ingredients:
            ing_clean = ing.lower().strip()

            if ing_clean in risk_chemicals:
                risk_ingredients.append(ing)
                ingredients_with_status.append({
                    "name": ing,
                    "status": "riskli"
                })
            else:
                safe_ingredients.append(ing)
                ingredients_with_status.append({
                    "name": ing,
                    "status": "güvenli"
                })
                unknown_ingredients.append(ing)  # Geriye dönük uyumluluk için

        total = len(ingredients)
        risk_score = int((len(risk_ingredients) / total) * 100) if total > 0 else 0
        risk_label = get_risk_label(risk_score)

        return jsonify({
            "status": "success",
            "total_ingredients": total,
            "risk_score": risk_score,
            "risk_label": risk_label,
            "risk_ingredients": risk_ingredients,
            "safe_ingredients": safe_ingredients,
            "unknown_ingredients": unknown_ingredients,
            "ingredients_with_status": ingredients_with_status  # Yeni: Her ingredient için status
        })
        
    except Exception as e:
        error_msg = str(e)
        traceback.print_exc()
        return jsonify({
            "error": f"Analiz hatası: {error_msg}",
            "traceback": traceback.format_exc() if app.debug else None
        }), 500


# =====================================
# UYGULAMAYI ÇALIŞTIR
# =====================================
if __name__ == "__main__":
    print("🔥 BU APP.PY DOSYASI ÇALIŞIYOR 🔥")
    app.run(host="0.0.0.0", port=8000, debug=True)

