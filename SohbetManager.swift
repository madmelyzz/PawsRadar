import Foundation
import Combine  // <-- SwiftUI'ın Published/ObservableObject kalbini oluşturan kütüphaneyi doğrudan ekledik
import SwiftUI
import FirebaseFirestore
import FirebaseAuth

// MARK: - Mesaj Veri Modeli
struct SohbetMesaji: Identifiable, Codable {
    @DocumentID var id: String?
    let senderId: String
    let receiverId: String
    let mesajMetni: String
    let tarih: Date
    
    var bendenMi: Bool {
        return senderId == Auth.auth().currentUser?.uid
    }
}

// MARK: - Sohbet Yönetim Merkezi
class SohbetManager: ObservableObject {
    @Published var mesajlar: [SohbetMesaji] = []
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    func mesajlariCanliDinle(karsiKullaniciId: String) {
        guard let mevcutKullaniciId = Auth.auth().currentUser?.uid else { return }
        
        listener?.remove()
        
        listener = db.collection("Mesajlar")
            .whereField("senderId", in: [mevcutKullaniciId, karsiKullaniciId])
            .whereField("receiverId", in: [mevcutKullaniciId, karsiKullaniciId])
            .order(by: "tarih", descending: false)
            .addSnapshotListener { querySnapshot, error in
                if let error = error {
                    print("❌ Mesajlar dinlenirken hata oluştu: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else { return }
                
                DispatchQueue.main.async {
                    self.mesajlar = documents.compactMap { doc -> SohbetMesaji? in
                        try? doc.data(as: SohbetMesaji.self)
                    }
                }
            }
    }
    
    func mesajGonder(aliciId: String, metin: String) {
        guard let mevcutKullaniciId = Auth.auth().currentUser?.uid, !metin.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let yeniMesaj = SohbetMesaji(
            senderId: mevcutKullaniciId,
            receiverId: aliciId,
            mesajMetni: metin,
            tarih: Date()
        )
        
        do {
            _ = try db.collection("Mesajlar").addDocument(from: yeniMesaj)
            print("🚀 Mesaj başarıyla Firestore'a yazıldı.")
        } catch {
            print("❌ Mesaj gönderilemedi: \(error.localizedDescription)")
        }
    }
    
    deinit {
        listener?.remove()
    }
}
