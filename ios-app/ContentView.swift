//
//  ContentView.swift
//  KozmetikIcerikAnalizi
//

import SwiftUI
import UIKit

// MARK: - Response Model
struct IngredientWithStatus: Codable {
    let name: String
    let status: String  // "riskli" veya "güvenli"
}

struct AnalysisResponse: Codable {
    let status: String
    let ocr_text: String?
    let total_ingredients: Int
    let risk_score: Int
    let risk_label: String
    let risk_ingredients: [String]
    let safe_ingredients: [String]?
    let unknown_ingredients: [String]
    let ingredients_with_status: [IngredientWithStatus]?  // Yeni: Her ingredient için status
    let error: String?
    
    enum CodingKeys: String, CodingKey {
           case status
           case ocr_text
           case total_ingredients
           case risk_score
           case risk_label
           case risk_ingredients
           case safe_ingredients
           case unknown_ingredients
           case ingredients_with_status
           case error
       }
}

// MARK: - Backend Service
class KozmetikAnalizService {
    // ⚠️ ÖNEMLİ: Mac'inizin IP adresini buraya yazın
    // Terminal'de: ifconfig | grep "inet " | grep -v 127.0.0.1
    // Hotspot IP: 172.20.10.3
    static let baseURL = "http://172.20.10.3:8000"
    
    // MARK: - Görsel Yükleme ve Analiz (Optimize Edilmiş)
    static func analizEt(image: UIImage, completion: @escaping (Result<AnalysisResponse, Error>) -> Void) {
        // Görsel boyutunu optimize et (daha hızlı yükleme için)
        let maxDimension: CGFloat = 1024
        let resizedImage = image.resized(toMaxDimension: maxDimension)
        
        guard let imageData = resizedImage.jpegData(compressionQuality: 0.7) else {
            completion(.failure(NSError(domain: "ImageError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Görsel dönüştürülemedi"])))
            return
        }
        
        let url = URL(string: "\(baseURL)/upload")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        // ⚠️ OCR işlemi uzun sürebilir, timeout'u artır
        request.timeoutInterval = 120 // 2 dakika
        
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
        
        // URLSession configuration - timeout ayarları
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 120 // 2 dakika
        config.timeoutIntervalForResource = 120 // 2 dakika
        let session = URLSession(configuration: config)
        
        // İstek gönder
        session.dataTask(with: request) { data, response, error in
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
            DispatchQueue.main.async {
                completion(false, "Geçersiz URL")
            }
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 10

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, "Bağlantı hatası: \(error.localizedDescription)")
                    return
                }

                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    completion(true, "Backend bağlantısı başarılı!")
                } else {
                    completion(false, "Backend yanıt vermiyor")
                }
            }
        }.resume()
    }
}

struct ContentView: View {
    // MARK: - State Variables
    @State private var image: UIImage?
    @State private var isLoading = false
    @State private var analysisResult: AnalysisResponse?
    @State private var recognizedText: String = ""
    @State private var showImagePicker = false
    @State private var sourceType: UIImagePickerController.SourceType = .photoLibrary
    @State private var errorMessage: String? = nil
    
    var body: some View {
        ZStack {
            // Arka plan gradient (Modern)
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Başlık (Modern)
                    VStack(spacing: 8) {
                        Text("🧴")
                            .font(.system(size: 60))
                        
                        Text("Kozmetik İçerik Analizi")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Text("Ürün etiketini tarayın ve içerikleri analiz edin")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 10)
                    
                    // Görsel (Modern Card)
                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                            .padding(.horizontal)
                    } else {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.gray.opacity(0.1), Color.gray.opacity(0.2)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 250)
                            .overlay(
                                VStack(spacing: 12) {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.gray.opacity(0.5))
                                    Text("Henüz fotoğraf seçilmedi")
                                        .font(.headline)
                                        .foregroundColor(.gray)
                                }
                            )
                            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                            .padding(.horizontal)
                    }
                    
                    // Butonlar (Modern)
                    HStack(spacing: 15) {
                        Button(action: {
                            sourceType = .camera
                            showImagePicker = true
                        }) {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("Kamera")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .font(.headline)
                            .cornerRadius(12)
                            .shadow(color: .blue.opacity(0.3), radius: 5, x: 0, y: 3)
                        }
                        .disabled(isLoading)
                        
                        Button(action: {
                            sourceType = .photoLibrary
                            showImagePicker = true
                        }) {
                            HStack {
                                Image(systemName: "photo.fill")
                                Text("Galeri")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.green, Color.green.opacity(0.8)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .font(.headline)
                            .cornerRadius(12)
                            .shadow(color: .green.opacity(0.3), radius: 5, x: 0, y: 3)
                        }
                        .disabled(isLoading)
                    }
                    .padding(.horizontal)
                    
                    // Analiz Butonu
                    if image != nil {
                        Button(action: {
                            analizEt()
                        }) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    Text("Analiz ediliyor...")
                                } else {
                                    Image(systemName: "magnifyingglass")
                                    Text("Analiz Et")
                                }
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.purple, Color.purple.opacity(0.8)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: .purple.opacity(0.3), radius: 5, x: 0, y: 3)
                        }
                        .disabled(isLoading)
                        .padding(.horizontal)
                    }
                    
                    // Loading (Modern)
                    if isLoading {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                            Text("Analiz ediliyor...")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            Text("Bu işlem birkaç saniye sürebilir")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(30)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.9))
                                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        )
                        .padding(.horizontal)
                    }
                    
                    // Sonuçlar (Modern Cards)
                    if let result = analysisResult {
                        VStack(spacing: 20) {
                            // Risk Skoru Card (Büyük ve Öne Çıkan)
                            VStack(spacing: 12) {
                                Text("Risk Skoru")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Text("%\(result.risk_score)")
                                    .font(.system(size: 48, weight: .bold, design: .rounded))
                                    .foregroundColor(riskColor(for: result.risk_label))
                                Text(result.risk_label)
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .foregroundColor(riskColor(for: result.risk_label))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(30)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                riskColor(for: result.risk_label).opacity(0.15),
                                                riskColor(for: result.risk_label).opacity(0.05)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(riskColor(for: result.risk_label).opacity(0.3), lineWidth: 2)
                            )
                            .shadow(color: riskColor(for: result.risk_label).opacity(0.2), radius: 10, x: 0, y: 5)
                            .padding(.horizontal)
                            
                            // İstatistikler
                            HStack(spacing: 20) {
                                VStack {
                                    Text("\(result.total_ingredients)")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.primary)
                                    Text("Toplam İçerik")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.7))
                                )
                                
                                VStack {
                                    Text("\(result.risk_ingredients.count)")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.red)
                                    Text("Riskli")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.7))
                                )
                            }
                            .padding(.horizontal)
                            
                            // Tüm İçerikler (Riskli/Güvenli ile birlikte)
                            if let ingredientsWithStatus = result.ingredients_with_status, !ingredientsWithStatus.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "list.bullet")
                                            .foregroundColor(.blue)
                                        Text("Tüm İçerikler")
                                            .font(.headline)
                                            .foregroundColor(.blue)
                                    }
                                    
                                    ForEach(ingredientsWithStatus, id: \.name) { ingredient in
                                        HStack(alignment: .top, spacing: 12) {
                                            // Durum badge'i
                                            HStack(spacing: 4) {
                                                Image(systemName: ingredient.status == "riskli" ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                                    .font(.caption)
                                                Text(ingredient.status == "riskli" ? "Riskli" : "Güvenli")
                                                    .font(.caption)
                                                    .fontWeight(.semibold)
                                            }
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(
                                                Capsule()
                                                    .fill(ingredient.status == "riskli" ? Color.red.opacity(0.15) : Color.green.opacity(0.15))
                                            )
                                            .foregroundColor(ingredient.status == "riskli" ? .red : .green)
                                            .frame(width: 80, alignment: .leading)
                                            
                                            // İçerik adı
                                            Text(ingredient.name)
                                                .font(.body)
                                                .foregroundColor(.primary)
                                                .fixedSize(horizontal: false, vertical: true)
                                            
                                            Spacer()
                                        }
                                        .padding(.vertical, 6)
                                        .padding(.horizontal, 8)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(ingredient.status == "riskli" ? Color.red.opacity(0.05) : Color.green.opacity(0.05))
                                        )
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(20)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.blue.opacity(0.05))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.blue.opacity(0.2), lineWidth: 1)
                                )
                                .padding(.horizontal)
                            } else {
                                // Geriye dönük uyumluluk - Eski format
                                // Riskli İçerikler Card
                                if !result.risk_ingredients.isEmpty {
                                    VStack(alignment: .leading, spacing: 12) {
                                        HStack {
                                            Image(systemName: "exclamationmark.triangle.fill")
                                                .foregroundColor(.red)
                                            Text("Riskli İçerikler")
                                                .font(.headline)
                                                .foregroundColor(.red)
                                        }
                                        
                                        ForEach(result.risk_ingredients, id: \.self) { ingredient in
                                            HStack(alignment: .top, spacing: 8) {
                                                Text("•")
                                                    .foregroundColor(.red)
                                                Text(ingredient)
                                                    .font(.body)
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                            .padding(.vertical, 4)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(20)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.red.opacity(0.1))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                                    )
                                    .padding(.horizontal)
                                }
                                
                                // Bilinmeyen İçerikler Card
                                if !result.unknown_ingredients.isEmpty {
                                    VStack(alignment: .leading, spacing: 12) {
                                        HStack {
                                            Image(systemName: "questionmark.circle.fill")
                                                .foregroundColor(.orange)
                                            Text("Bilinmeyen İçerikler")
                                                .font(.headline)
                                                .foregroundColor(.orange)
                                        }
                                        
                                        ForEach(Array(result.unknown_ingredients.prefix(10)), id: \.self) { ingredient in
                                            HStack(alignment: .top, spacing: 8) {
                                                Text("•")
                                                    .foregroundColor(.orange)
                                                Text(ingredient)
                                                    .font(.body)
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                            .padding(.vertical, 4)
                                        }
                                        
                                        if result.unknown_ingredients.count > 10 {
                                            Text("... ve \(result.unknown_ingredients.count - 10) tane daha")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                                .padding(.top, 4)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(20)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.orange.opacity(0.1))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                                    )
                                    .padding(.horizontal)
                                }
                            }
                        }
                        .padding(.bottom, 20)
                    }
                    
                    // OCR Metni (Debug - Gizli)
                    if let result = analysisResult, let ocrText = result.ocr_text, !ocrText.isEmpty {
                        DisclosureGroup {
                            ScrollView {
                                Text(ocrText)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(maxHeight: 150)
                        } label: {
                            HStack {
                                Image(systemName: "text.viewfinder")
                                Text("OCR Metni")
                            }
                            .font(.caption)
                            .foregroundColor(.secondary)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.05))
                        )
                        .padding(.horizontal)
                    }
                    
                    // Hata Mesajı
                    if let errorMessage = errorMessage {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("❌ Hata")
                                .font(.headline)
                                .foregroundColor(.red)
                            Text(errorMessage)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                        }
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $image, sourceType: sourceType)
        }
        .onAppear {
            // Backend bağlantısını test et
            testBackendConnection()
        }
    }
    
    // MARK: - Functions
    private func analizEt() {
        guard let image = image else { return }
        print("📤 Analiz isteği gönderiliyor (görsel mevcut)")

        isLoading = true
        analysisResult = nil
        errorMessage = nil
        recognizedText = ""

        KozmetikAnalizService.analizEt(image: image) { (result: Result<AnalysisResponse, Error>) in
            DispatchQueue.main.async {
                isLoading = false

                switch result {
                case .success(let response):
                    analysisResult = response
                    recognizedText = response.ocr_text ?? ""
                    errorMessage = nil
                    print("✅ Analiz başarılı: \(response.total_ingredients) içerik bulundu")
                case .failure(let error):
                    let errorMsg = error.localizedDescription
                    errorMessage = errorMsg
                    print("❌ Hata: \(errorMsg)")
                }
            }
        }
    }
    
    private func testBackendConnection() {
        KozmetikAnalizService.testBaglanti { (basarili: Bool, mesaj: String) in
            DispatchQueue.main.async {
                if basarili {
                    print("✅ \(mesaj)")
                } else {
                    print("⚠️ \(mesaj)")
                }
            }
        }
    }
    
    private func riskColor(for label: String) -> Color {
        switch label {
        case "High Risk":
            return .red
        case "Medium Risk":
            return .orange
        case "Low Risk":
            return .green
        default:
            return .primary
        }
    }
}

// MARK: - Image Picker (Basit Versiyon)
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var sourceType: UIImagePickerController.SourceType
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.image = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.image = originalImage
            }
            picker.dismiss(animated: true)
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

#Preview {
        ContentView()
}
