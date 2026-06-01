import SwiftUI

struct SohbetView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var sohbetManager = SohbetManager()
    @State private var mesajMetni = ""
    
    let karsiKullaniciId: String
    let ilanBasligi: String
    let temaMavisi = Color(red: 0.54, green: 0.81, blue: 0.94)
    
    var body: some View {
        NavigationView {
            VStack {
                // MARK: - Canlı Mesaj Listesi
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(sohbetManager.mesajlar) { mesaj in
                                HStack {
                                    if mesaj.bendenMi {
                                        Spacer()
                                        Text(mesaj.mesajMetni)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .background(temaMavisi)
                                            .foregroundColor(.white)
                                            .cornerRadius(16, corners: [.topLeft, .topRight, .bottomLeft])
                                    } else {
                                        Text(mesaj.mesajMetni)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .background(Color(.systemGray6))
                                            .foregroundColor(.primary)
                                            .cornerRadius(16, corners: [.topLeft, .topRight, .bottomRight])
                                        Spacer()
                                    }
                                }
                                .padding(.horizontal, 14)
                                .id(mesaj.id)
                            }
                        }
                        .padding(.vertical)
                    }
                    // Yeni mesaj geldiğinde ekranı otomatik en alta kaydırır
                    .onChange(of: sohbetManager.mesajlar.count) { _ in
                        if let sonMesajId = sohbetManager.mesajlar.last?.id {
                            withAnimation { proxy.scrollTo(sonMesajId, anchor: .bottom) }
                        }
                    }
                }
                
                // MARK: - Alt Mesaj Yazma Alanı (Input Bar)
                HStack(spacing: 12) {
                    TextField("Mesajınızı yazın...", text: $mesajMetni)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(20)
                        .font(.subheadline)
                    
                    Button(action: {
                        sohbetManager.mesajGonder(aliciId: karsiKullaniciId, metin: mesajMetni)
                        mesajMetni = ""
                    }) {
                        Image(systemName: "paperplane.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(mesajMetni.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : temaMavisi)
                            .clipShape(Circle())
                    }
                    .disabled(mesajMetni.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding()
                .background(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 5, y: -3)
            }
            .navigationTitle(ilanBasligi)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Kapat") { dismiss() }.foregroundColor(.red)
                }
            }
            .onAppear {
                // Sayfa açıldığı an iki kullanıcı arasındaki Firestore havuzunu canlı dinlemeye başlar
                sohbetManager.mesajlariCanliDinle(karsiKullaniciId: karsiKullaniciId)
            }
        }
    }
}

// Balon köşelerini WhatsApp gibi özelleştirebilmek için gerekli minik uzantı (Extension)
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape( RoundedCorner(radius: radius, corners: corners) )
    }
}
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
