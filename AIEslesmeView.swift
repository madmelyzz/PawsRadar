import SwiftUI
import UIKit

struct AIEslesmeView: View {
    @Environment(\.dismiss) var dismiss
    let mevcutIlanlar: [KayipIlan]
    @StateObject private var aiManager = AIEslesmeManager()
    @State private var inputImage: UIImage? = nil
    @State private var showImagePicker = false
    @State private var imageSource: UIImagePickerController.SourceType = .camera
    @State private var showSourceSecim = false
    @State private var radarDonuyor = false
    let temaMavisi = Color(red: 0.54, green: 0.81, blue: 0.94)

    init(mevcutIlanlar: [KayipIlan]) {
        self.mevcutIlanlar = mevcutIlanlar
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if let image = inputImage {
                    ZStack {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 260, height: 260)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(temaMavisi, lineWidth: 4))
                            .shadow(radius: 10)
                        if aiManager.analizEdiliyor {
                            Circle()
                                .stroke(temaMavisi.opacity(0.4), lineWidth: 20)
                                .frame(width: 280, height: 280)
                                .scaleEffect(radarDonuyor ? 1.1 : 0.9)
                                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: radarDonuyor)
                                .onAppear { radarDonuyor = true }
                        }
                    }
                    .padding(.top, 20)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "cpu")
                            .font(.system(size: 70))
                            .foregroundColor(temaMavisi)
                        Text("Yapay Zeka Eşleştirme Radarı")
                            .font(.headline)
                        Text("Sokakta bulduğunuz bir patinin fotoğrafını çekerek veritabanındaki ilanlarla yapay zeka tabanlı eşleştirme yapabilirsiniz.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                    }
                    .frame(maxHeight: .infinity)
                }

                if aiManager.analizEdiliyor {
                    ProgressView("Pati analiz ediliyor ve veritabanı taranıyor...")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding()
                } else if let sonuc = aiManager.sonuclar {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.green)
                            Text("AI Tespiti: \(sonuc.tahminEtiketi)")
                                .font(.headline)
                        }
                        .padding(.horizontal)
                        Text("Olası Eşleşmeler:")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(sonuc.eslesenIlanlar, id: \.id) { ilan in
                                    VStack(alignment: .leading) {
                                        Text(ilan.baslik)
                                            .font(.headline)
                                        Text(ilan.tur)
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                        Text(ilan.renk)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .lineLimit(2)
                                    }
                                    .padding()
                                    .frame(width: 200, height: 110)
                                    .background(Color(.systemBackground))
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 10)
                        }
                    }
                    .background(temaMavisi.opacity(0.15))
                    .cornerRadius(16)
                    .padding()
                }

                Spacer()

                if inputImage == nil {
                    Button(action: { showSourceSecim = true }) {
                        HStack {
                            Image(systemName: "camera.fill")
                            Text("Fotoğraf Çek / Yükle")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(temaMavisi)
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                    }
                } else if !aiManager.analizEdiliyor && aiManager.sonuclar == nil {
                    Button(action: {
                        if let img = inputImage {
                            aiManager.patiyiAnalizEt(uiImage: img, mevcutIlanlar: mevcutIlanlar)
                        }
                    }) {
                        HStack {
                            Image(systemName: "sparkles")
                            Text("Yapay Zeka ile Eşleştir")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.green)
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                    }
                } else if aiManager.sonuclar != nil {
                    Button(action: {
                        inputImage = nil
                        aiManager.temizle()
                    }) {
                        Text("Yeni Tarama Yap")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(temaMavisi)
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                    }
                }
            }
            .navigationTitle("AI Pati Radarı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Kapat") { dismiss() }.foregroundColor(.red)
                }
            }
            .confirmationDialog("Fotoğraf Kaynağı", isPresented: $showSourceSecim) {
                Button("Kamera") { imageSource = .camera; showImagePicker = true }
                Button("Fotoğraf Kütüphanesi") { imageSource = .photoLibrary; showImagePicker = true }
                Button("İptal", role: .cancel) {}
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $inputImage, sourceType: imageSource)
            }
        }
    }
}

#Preview {
    AIEslesmeView(mevcutIlanlar: [])
}
