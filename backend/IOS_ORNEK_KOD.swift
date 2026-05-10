//
//  KozmetikAnalizService.swift
//  iOS Uygulamanız için Backend Entegrasyonu
//

import UIKit
import Foundation

// MARK: - Response Modelleri
struct AnalysisResponse: Codable {
    let status: String
    let ocr_text: String?
    let total_ingredients: Int
    let risk_score: Int
    let risk_label: String
    let risk_ingredients: [String]
    let unknown_ingredients: [String]
    let error: String?
}

// MARK: - Backend Servisi
class KozmetikAnalizService {
    
    // ⚠️ ÖNEMLİ: Mac'inizin IP adresini buraya yazın
    // Terminal'de şu komutu çalıştırın: ifconfig | grep "inet " | grep -v 127.0.0.1
    // Örnek: "http://192.168.1.100:8000"
    static let baseURL = "http://192.168.1.49:8000" // Mac'inizin IP'sini yazın
    
    // MARK: - Görsel Yükleme ve Analiz
    static func analizEt(image: UIImage, completion: @escaping (Result<AnalysisResponse, Error>) -> Void) {
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            completion(.failure(NSError(domain: "ImageError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Görsel dönüştürülemedi"])))
            return
        }
        
        let url = URL(string: "\(baseURL)/upload")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        // Multipart form-data oluştur
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Boundary başlangıcı
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        // İstek gönder
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "NetworkError", code: -2, userInfo: [NSLocalizedDescriptionKey: "Veri alınamadı"])))
                return
            }
            
            // HTTP status kontrolü
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode != 200 {
                    if let errorData = try? JSONDecoder().decode([String: String].self, from: data),
                       let errorMessage = errorData["error"] {
                        completion(.failure(NSError(domain: "BackendError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorMessage])))
                    } else {
                        completion(.failure(NSError(domain: "BackendError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "Backend hatası: \(httpResponse.statusCode)"])))
                    }
                    return
                }
            }
            
            // JSON parse
            do {
                let result = try JSONDecoder().decode(AnalysisResponse.self, from: data)
                completion(.success(result))
            } catch {
                print("JSON Parse Error: \(error)")
                print("Response Data: \(String(data: data, encoding: .utf8) ?? "nil")")
                completion(.failure(error))
            }
        }.resume()
    }
    
    // MARK: - Backend Bağlantı Testi
    static func testBaglanti(completion: @escaping (Bool, String) -> Void) {
        guard let url = URL(string: "\(baseURL)/") else {
            completion(false, "Geçersiz URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(false, "Bağlantı hatası: \(error.localizedDescription)")
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                completion(true, "Backend bağlantısı başarılı!")
            } else {
                completion(false, "Backend yanıt vermiyor")
            }
        }.resume()
    }
}

// MARK: - ViewController Örneği
class KozmetikAnalizViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var analizButton: UIButton!
    @IBOutlet weak var sonucLabel: UILabel!
    @IBOutlet weak var riskLabel: UILabel!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!
    
    var secilenGorsel: UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Backend bağlantısını test et
        testBackendBaglantisi()
    }
    
    // MARK: - Backend Bağlantı Testi
    func testBackendBaglantisi() {
        KozmetikAnalizService.testBaglanti { [weak self] basarili, mesaj in
            DispatchQueue.main.async {
                if basarili {
                    print("✅ \(mesaj)")
                } else {
                    let alert = UIAlertController(
                        title: "Backend Bağlantı Hatası",
                        message: "\(mesaj)\n\nMac'inizin IP adresini ve backend'in çalıştığından emin olun.",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "Tamam", style: .default))
                    self?.present(alert, animated: true)
                }
            }
        }
    }
    
    // MARK: - Görsel Seçme
    @IBAction func gorselSecButtonTapped(_ sender: UIButton) {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .camera // Kamera kullan
        picker.allowsEditing = true
        present(picker, animated: true)
    }
    
    // MARK: - Analiz Et
    @IBAction func analizButtonTapped(_ sender: UIButton) {
        guard let gorsel = secilenGorsel else {
            let alert = UIAlertController(title: "Uyarı", message: "Lütfen önce bir görsel seçin", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Tamam", style: .default))
            present(alert, animated: true)
            return
        }
        
        // Loading göster
        loadingIndicator.startAnimating()
        analizButton.isEnabled = false
        sonucLabel.text = "Analiz ediliyor..."
        
        // Backend'e gönder
        KozmetikAnalizService.analizEt(image: gorsel) { [weak self] result in
            DispatchQueue.main.async {
                self?.loadingIndicator.stopAnimating()
                self?.analizButton.isEnabled = true
                
                switch result {
                case .success(let response):
                    self?.sonuclariGoster(response: response)
                    
                case .failure(let error):
                    self?.hataGoster(error: error)
                }
            }
        }
    }
    
    // MARK: - Sonuçları Göster
    func sonuclariGoster(response: AnalysisResponse) {
        var sonucMetni = ""
        
        sonucMetni += "📊 Toplam İçerik: \(response.total_ingredients)\n"
        sonucMetni += "⚠️ Risk Skoru: %\(response.risk_score)\n"
        sonucMetni += "🏷️ Risk Etiketi: \(response.risk_label)\n\n"
        
        if !response.risk_ingredients.isEmpty {
            sonucMetni += "🔴 Riskli İçerikler:\n"
            for ingredient in response.risk_ingredients {
                sonucMetni += "• \(ingredient)\n"
            }
            sonucMetni += "\n"
        }
        
        if !response.unknown_ingredients.isEmpty {
            sonucMetni += "❓ Bilinmeyen İçerikler:\n"
            for ingredient in response.unknown_ingredients.prefix(10) {
                sonucMetni += "• \(ingredient)\n"
            }
        }
        
        sonucLabel.text = sonucMetni
        
        // Risk etiketine göre renk
        switch response.risk_label {
        case "High Risk":
            riskLabel.text = "🔴 YÜKSEK RİSK"
            riskLabel.textColor = .red
        case "Medium Risk":
            riskLabel.text = "🟡 ORTA RİSK"
            riskLabel.textColor = .orange
        case "Low Risk":
            riskLabel.text = "🟢 DÜŞÜK RİSK"
            riskLabel.textColor = .green
        default:
            riskLabel.text = response.risk_label
            riskLabel.textColor = .label
        }
    }
    
    // MARK: - Hata Göster
    func hataGoster(error: Error) {
        let alert = UIAlertController(
            title: "Analiz Hatası",
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Tamam", style: .default))
        present(alert, animated: true)
        
        sonucLabel.text = "❌ Hata: \(error.localizedDescription)"
    }
    
    // MARK: - UIImagePickerControllerDelegate
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let editedImage = info[.editedImage] as? UIImage {
            secilenGorsel = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            secilenGorsel = originalImage
        }
        
        imageView.image = secilenGorsel
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

