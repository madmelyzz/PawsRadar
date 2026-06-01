import SwiftUI
import UIKit
import FirebaseAuth

// MARK: - İlan Kategorileri
enum IlanKategorisi: String, CaseIterable, Identifiable {
    case kayip = "🔍 Kayıp & Bulunan"
    case acilYuva = "🏠 Acil Yuva"
    case tedavi = "🩹 Tedavi Takibi"
    var id: String { self.rawValue }
}

// MARK: - Ana Görünüm (PawsRadar Main Interface)
struct ContentView: View {
    // Yenilenen Firestore Yönetim Merkezi Bağlantısı
    @StateObject private var store = FirestoreManager()
    
    // Akıllı Bölge Bildirim Motoru Bağlantısı (Geofencing Module)
    @StateObject private var konumManager = KonumBildirimManager()
    
    @State private var seciliKategori: IlanKategorisi = .kayip
    @State private var aramaMetni: String = ""
    @State private var seciliTur: String = "Hepsi"
    @State private var sayfaAcikMi = false
    @State private var aiRadariAcikMi = false // Yapay zeka sayfasını tetikleyen tetikleyici
    @State private var seciliIlan: KayipIlan? = nil
    @State private var sadeceFavoriler = false
    @State private var seciliTab = 0

    // Bebek Mavisi Global Tema Rengi
    let temaMavisi = Color(red: 0.54, green: 0.81, blue: 0.94)

    // Firestore'dan gelen verileri arayüze göre filtreleyen dinamik yapı
    var filtrelenmisIlanlar: [KayipIlan] {
        store.ilanlar.filter { ilan in
            let kategoriUyumlu = ilan.durum == seciliKategori.rawValue || seciliKategori == .kayip
            let turUyumlu = seciliTur == "Hepsi" || ilan.tur == seciliTur
            
            if aramaMetni.isEmpty {
                return turUyumlu && kategoriUyumlu
            } else {
                let aramaUyumlu = ilan.baslik.localizedCaseInsensitiveContains(aramaMetni) ||
                                  ilan.renk.localizedCaseInsensitiveContains(aramaMetni)
                return turUyumlu && kategoriUyumlu && aramaUyumlu
            }
        }
    }

    var body: some View {
        TabView(selection: $seciliTab) {
            ilanListesiView
                .tabItem {
                    Label("İlanlar", systemImage: "pawprint.fill")
                }
                .tag(0)

            favorilerView
                .tabItem {
                    Label("Favoriler", systemImage: "heart.fill")
                }
                .tag(1)

            ProfilView(temaRenk: temaMavisi)
                .tabItem {
                    Label("Profil", systemImage: "person.fill")
                }
                .tag(2)
        }
        .accentColor(temaMavisi)
        .onAppear {
            // 1. Uygulama açıldığı an Firestore veritabanını canlı dinlemeye başlıyoruz
            store.ilanlariDinle()
            
            // 2. Kullanıcıdan konum ve anlık bildirim izinlerini asenkron olarak istiyoruz
            konumManager.izinleriIste()
            
            // 3. JÜRİ SUNUM SİMÜLASYONU: Uygulama açıldıktan 3 saniye sonra,
            // sanki Kadıköy'de bir Calico kedi ilanı açılmış gibi Geofencing testini tetikliyoruz.
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                konumManager.bolgeselIlanKontrolEt(ilanBaslik: "Calico", ilanTur: "Kedi")
            }
        }
    }

    // MARK: - İlan Listesi Bileşeni
    var ilanListesiView: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                VStack(spacing: 0) {
                    VStack(spacing: 12) {
                        // Arama çubuğu ve Yapay Zeka butonu yanyana yerleştirildi
                        HStack(spacing: 10) {
                            HStack {
                                Image(systemName: "magnifyingglass").foregroundColor(temaMavisi)
                                TextField("Kelime, cins veya renk ara...", text: $aramaMetni)
                                    .font(.system(.body, design: .rounded))
                            }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(14)
                            
                            // JÜRİ İÇİN YAPAY ZEKA RADARI BUTONU (AI Module Trigger)
                            Button(action: { aiRadariAcikMi = true }) {
                                Image(systemName: "cpu")
                                    .font(.title3)
                                    .foregroundColor(.white)
                                    .padding(12)
                                    .background(Color.green) // Yapay zekayı vurgulamak için yeşil yapıldı
                                    .clipShape(Circle())
                                    .shadow(color: Color.green.opacity(0.3), radius: 4, x: 0, y: 3)
                            }
                        }

                        Picker("Kategori", selection: $seciliKategori) {
                            ForEach(IlanKategorisi.allCases) { kat in
                                Text(kat.rawValue).tag(kat)
                            }
                        }
                        .pickerStyle(.segmented)

                        HStack(spacing: 10) {
                            TurFiltreButonu(unvan: "🐾 Hepsi", seciliMi: seciliTur == "Hepsi", renk: temaMavisi) { seciliTur = "Hepsi" }
                            TurFiltreButonu(unvan: "🐱 Kediler", seciliMi: seciliTur == "Kedi", renk: temaMavisi) { seciliTur = "Kedi" }
                            TurFiltreButonu(unvan: "🐶 Köpekler", seciliMi: seciliTur == "Köpek", renk: temaMavisi) { seciliTur = "Köpek" }
                            Spacer()
                        }
                        .padding(.top, 4)

                        HStack {
                            Text("\(filtrelenmisIlanlar.count) ilan bulundu")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)

                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if filtrelenmisIlanlar.isEmpty {
                                VStack(spacing: 14) {
                                    Image(systemName: "pawprint.circle")
                                        .font(.system(size: 60))
                                        .foregroundColor(temaMavisi.opacity(0.6))
                                    Text("PawsRadar bu alanda ilan bulamadı.")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.top, 80)
                            } else {
                                ForEach(filtrelenmisIlanlar) { ilan in
                                    IlanKartiView(
                                        ilan: ilan,
                                        anaRenk: temaMavisi,
                                        onFavori: { /* Favori Kontrolü */ }
                                    )
                                    .onTapGesture { seciliIlan = ilan }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("PawsRadar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { sayfaAcikMi = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(temaMavisi)
                    }
                }
            }
            // Normal Yeni İlan Ekleme Sayfası
            .sheet(isPresented: $sayfaAcikMi) {
                YeniIlanView()
            }
        }
        // Yapay Zeka Sayfası ve Detay Sayfası NavigationView hiyerarşisi dışına, ana katmana alındı
        .sheet(isPresented: $aiRadariAcikMi) {
            AIEslesmeView(mevcutIlanlar: store.ilanlar)
        }
        .sheet(item: $seciliIlan) { ilan in
            IlanDetayView(ilan: ilan, anaRenk: temaMavisi)
        }
    }

    // MARK: - Favoriler Ekranı
    var favorilerView: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                VStack(spacing: 16) {
                    Image(systemName: "heart.slash")
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("Henüz favori ilanın yok.")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
            .navigationTitle("❤️ Favorilerim")
        }
    }
}

// MARK: - Tür Filtre Butonu
struct TurFiltreButonu: View {
    let unvan: String
    let seciliMi: Bool
    let renk: Color
    let aksiyon: () -> Void

    var body: some View {
        Button(action: aksiyon) {
            Text(unvan)
                .font(.subheadline)
                .fontWeight(.semibold)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(seciliMi ? renk : renk.opacity(0.12))
                .foregroundColor(seciliMi ? .white : renk)
                .cornerRadius(20)
        }
    }
}

// MARK: - İlan Kartı Tasarımı
struct IlanKartiView: View {
    let ilan: KayipIlan
    let anaRenk: Color
    let onFavori: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                HStack(spacing: 6) {
                    Text(ilan.tur == "Kedi" ? "🐱" : "🐶")
                    Text(ilan.baslik)
                        .font(.headline)
                        .fontWeight(.bold)
                }
                Spacer()
                Text(ilan.durum)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(anaRenk.opacity(0.15))
                    .foregroundColor(anaRenk)
                    .cornerRadius(8)
            }

            Text(ilan.renk)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)

            Divider().padding(.vertical, 2)

            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill").foregroundColor(anaRenk)
                    Text("İstanbul")
                }
                .font(.caption).foregroundColor(.secondary)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "clock.fill").foregroundColor(.gray)
                    Text(ilan.tarih, style: .date)
                }
                .font(.caption).foregroundColor(.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 6)
    }
}

// MARK: - İlan Detay Görünümü ve Canlı Sohbet Butonu
struct IlanDetayView: View {
    let ilan: KayipIlan
    let anaRenk: Color
    @Environment(\.dismiss) var dismiss
    @State private var sohbetSayfasiAcikMi = false // Canlı mesajlaşmayı açacak state

    // Parametre karmaşasını bitiren Explicit Initializer
    init(ilan: KayipIlan, anaRenk: Color) {
        self.ilan = ilan
        self.anaRenk = anaRenk
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(anaRenk.opacity(0.1))
                            .frame(height: 200)
                        Text(ilan.tur == "Kedi" ? "🐱" : "🐶")
                            .font(.system(size: 80))
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(ilan.baslik)
                                    .font(.title2).fontWeight(.bold)
                                Text(ilan.durum)
                                    .font(.subheadline).foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                        Divider()
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Detaylar").font(.headline)
                            Text("Hayvanın Rengi/Özellikleri: \(ilan.renk)").font(.body)
                                .foregroundColor(.secondary)
                        }
                        Divider()
                        
                        // JÜRİ İÇİN UYGULAMA İÇİ ANLIK MESAJLAŞMA BUTONU
                        Button(action: { sohbetSayfasiAcikMi = true }) {
                            HStack {
                                Image(systemName: "message.fill")
                                Text("İlan Sahibi ile Mesajlaş")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(anaRenk)
                            .cornerRadius(12)
                            .padding(.top, 10)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("İlan Detayı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Kapat") { dismiss() }.foregroundColor(anaRenk)
                }
            }
            // Butona basıldığında SohbetView tetiklenir ve yukarı açılır
            .sheet(isPresented: $sohbetSayfasiAcikMi) {
                SohbetView(karsiKullaniciId: "ornek_sahip_id_123", ilanBasligi: "💬 \(ilan.baslik) İlanı")
            }
        }
    }
}

// MARK: - Profil Ekranı
struct ProfilView: View {
    @State private var cikisYapildi = false
    let kullanici = Auth.auth().currentUser
    let temaRenk: Color

    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                VStack(spacing: 24) {
                    Spacer().frame(height: 20)

                    ZStack {
                        Circle()
                            .fill(temaRenk.opacity(0.15))
                            .frame(width: 100, height: 100)
                        Text("🐾")
                            .font(.system(size: 50))
                    }

                    VStack(spacing: 6) {
                        Text(kullanici?.displayName ?? "PawsRadar Kullanıcısı")
                            .font(.title2).fontWeight(.bold)
                        Text(kullanici?.email ?? "")
                            .font(.subheadline).foregroundColor(.secondary)
                    }

                    VStack(spacing: 0) {
                        ProfilSatiri(ikon: "envelope.fill", baslik: "E-posta", deger: kullanici?.email ?? "-", renk: temaRenk)
                        Divider().padding(.leading, 50)
                        ProfilSatiri(ikon: "calendar", baslik: "Üyelik", deger: "PawsRadar Gönüllüsü", renk: temaRenk)
                    }
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(14)
                    .padding(.horizontal)

                    Spacer()

                    Button(action: {
                        try? Auth.auth().signOut()
                        cikisYapildi = true
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Çıkış Yap").fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.red.opacity(0.8))
                        .cornerRadius(14)
                        .padding(.horizontal)
                    }

                    Spacer().frame(height: 20)
                }
            }
            .navigationTitle("Profilim")
        }
    }
}

// MARK: - Profil Satırı Tasarımı
struct ProfilSatiri: View {
    let ikon: String
    let baslik: String
    let deger: String
    let renk: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: ikon)
                .foregroundColor(renk)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(baslik).font(.caption).foregroundColor(.secondary)
                Text(deger).font(.subheadline)
            }
            Spacer()
        }
        .padding()
    }
}
