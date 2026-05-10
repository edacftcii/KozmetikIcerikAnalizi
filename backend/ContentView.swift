//
//  ContentView.swift
//  KozmetikIcerikAnalizi
//

import SwiftUI
import UIKit

// MARK: - Response Model
struct AnalysisResponse: Codable {
    let status: String
    let ocr_text: String?
    let total_ingredients: Int
    let risk_score: Int
    let risk_label: String
    let risk_ingredients: [String]
    let unknown_ingredients: [String]
    let error: String?
    
    enum CodingKeys: String, CodingKey {
        case status
        case ocr_text
        case total_ingredients
        case risk_score
        case risk_label
        case risk_ingredients
        case unknown_ingredients
        case error
    }
}

// MARK: - Backend Service
class KozmetikAnalizService {
    // ⚠️ ÖNEMLİ: Mac'inizin IP adresini buraya yazın
    static let baseURL = "http://192.168.1.49:8000"
    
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

struct ContentView: View {
    // MARK: - State Variables
    @State private var image: UIImage?
    @State private var isLoading = false
    @State private var analysisResult: AnalysisResponse?
    @State private var recognizedText: String = ""
    @State private var showImagePicker = false
    @State private var showCamera = false
    @State private var errorMessage: String? = nil
    
    var body: some View {
        ZStack {
            // Arka plan gradient
            LinearGradient(
                colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Başlık (Modern)
                    VStack(spacing: 8) {
                        Text("")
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
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 200)
                            .overlay(
                                VStack(spacing: 12) {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.white.opacity(0.7))
                                    Text("Görsel seçmek için butona tıklayın")
                                        .foregroundColor(.white.opacity(0.9))
                                }
                            )
                            .padding(.horizontal)
                    }
                    
                    // Butonlar
                    VStack(spacing: 16) {
                        // Görsel Seç Butonu
                        Button(action: {
                            showImagePicker = true
                        }) {
                            HStack {
                                Image(systemName: "photo.on.rectangle")
                                Text("Fotoğraf Seç")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        // Kamera Butonu
                        Button(action: {
                            showCamera = true
                        }) {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("Kamera ile Çek")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        // Analiz Et Butonu
                        Button(action: {
                            analizEt()
                        }) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: "magnifyingglass")
                                    Text("Analiz Et")
                                }
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(image != nil && !isLoading ? Color.purple : Color.gray)
                            .cornerRadius(12)
                        }
                        .disabled(image == nil || isLoading)
                        .padding(.horizontal)
                    }
                    .padding(.top)
                    
                    // Sonuçlar
                    if let result = analysisResult {
                        VStack(alignment: .leading, spacing: 16) {
                            // Risk Etiketi
                            HStack {
                                Spacer()
                                VStack {
                                    Text(result.risk_label)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(riskColor(for: result.risk_label))
                                    Text("Risk Skoru: %\(result.risk_score)")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(12)
                            .padding(.horizontal)
                            
                            // İstatistikler
                            VStack(alignment: .leading, spacing: 12) {
                                Text("📊 Analiz Sonuçları")
                                    .font(.headline)
                                    .padding(.bottom, 4)
                                
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("Toplam İçerik")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        Text("\(result.total_ingredients)")
                                            .font(.title3)
                                            .fontWeight(.bold)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing) {
                                        Text("Riskli İçerik")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        Text("\(result.risk_ingredients.count)")
                                            .font(.title3)
                                            .fontWeight(.bold)
                                            .foregroundColor(.red)
                                    }
                                }
                                
                                Divider()
                                
                                // Riskli İçerikler
                                if !result.risk_ingredients.isEmpty {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("🔴 Riskli İçerikler")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                        
                                        ForEach(result.risk_ingredients.prefix(10), id: \.self) { ingredient in
                                            Text("• \(ingredient)")
                                                .font(.caption)
                                                .foregroundColor(.red)
                                        }
                                    }
                                }
                                
                                // Bilinmeyen İçerikler
                                if !result.unknown_ingredients.isEmpty {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("❓ Bilinmeyen İçerikler")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                        
                                        ForEach(result.unknown_ingredients.prefix(10), id: \.self) { ingredient in
                                            Text("• \(ingredient)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(.top, 8)
                                }
                            }
                            .padding()
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                        .padding(.top)
                    }
                    
                    // OCR Metni (Debug için)
                    if !recognizedText.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("📝 OCR Metni")
                                .font(.headline)
                                .foregroundColor(.primary)
                            ScrollView {
                                Text(recognizedText)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(maxHeight: 200)
                        }
                        .padding()
                        .background(Color.white.opacity(0.95))
                        .cornerRadius(12)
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
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
        }
        .sheet(isPresented: $showImagePicker) {
            PhotoImagePicker(image: $image, sourceType: .photoLibrary)
        }
        .sheet(isPresented: $showCamera) {
            PhotoImagePicker(image: $image, sourceType: .camera)
        }
        .onAppear {
            // Backend bağlantısını test et
            testBackendConnection()
        }
    }
    
    // MARK: - Functions
    private func analizEt() {
        guard let image = image else { return }
        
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

// MARK: - Image Picker
struct PhotoImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) var presentationMode
    var sourceType: UIImagePickerController.SourceType
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = sourceType
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: PhotoImagePicker
        
        init(_ parent: PhotoImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.image = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.image = originalImage
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
