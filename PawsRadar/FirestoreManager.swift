import Foundation
import SwiftUI
import Combine
import FirebaseFirestore
import FirebaseAuth

// MARK: - İlan Veri Modeli
struct KayipIlan: Identifiable, Codable {
    var id: String = UUID().uuidString
    var baslik: String
    var tur: String
    var renk: String
    var tarih: Date = Date()
    var kullaniciId: String = Auth.auth().currentUser?.uid ?? ""
    var durum: String = "Kayıp"
}

// MARK: - Veritabanı Yönetim Merkezi
class FirestoreManager: ObservableObject {
    private let db: Firestore // Değişkeni yukarıda tanımlıyoruz, init içinde yapılandıracağız
    
    @Published var ilanlar = [KayipIlan]()
    @Published var yukleniyor = false
    
    // MARK: - Çevrimdışı Mod Yapılandırması (Mühendislik Katmanı)
    init() {
        let settings = FirestoreSettings()
        
        // 1. Çevrimdışı veri kalıcılığını (Local Cache) aktif ediyoruz
        settings.isPersistenceEnabled = true
        
        // 2. Önbellek boyutunu 100 MB olarak set ediyoruz (İlanlar için fazlasıyla yeterli)
        settings.cacheSizeBytes = 100 * 1024 * 1024
        
        // Ayarları Firestore instance'ına bağlıyoruz
        let firestoreDb = Firestore.firestore()
        firestoreDb.settings = settings
        self.db = firestoreDb
        
        print("📦 PawsRadar: Firestore Çevrimdışı Mod (Offline Persistence) Başarıyla Aktif Edildi!")
    }
    
    // MARK: - 1. Yeni İlan Ekleme Fonksiyonu
    func ilanEkle(baslik: String, tur: String, renk: String, completion: @escaping (Bool) -> Void) {
        let yeniIlan = KayipIlan(baslik: baslik, tur: tur, renk: renk)
        
        do {
            // "Ilanlar" koleksiyonuna veriyi model formatında güvenle yazıyoruz
            try db.collection("Ilanlar").document(yeniIlan.id).setData(from: yeniIlan)
            print("🚀 Yeni ilan başarıyla kaydedildi! (İnternet yoksa sıraya alındı)")
            completion(true)
        } catch {
            print("❌ Firestore ilan ekleme hatası: \(error.localizedDescription)")
            completion(false)
        }
    }
    
    // MARK: - 2. İlanları Canlı Dinleme / Çekme Fonksiyonu
    func ilanlariDinle() {
        yukleniyor = true
        
        db.collection("Ilanlar")
            .order(by: "tarih", descending: true)
            .addSnapshotListener { snapshot, error in
                self.yukleniyor = false
                
                if let error = error {
                    print("❌ Veri çekme hatası: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                self.ilanlar = documents.compactMap { doc -> KayipIlan? in
                    try? doc.data(as: KayipIlan.self)
                }
            }
    }
}
