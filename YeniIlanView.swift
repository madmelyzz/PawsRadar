import SwiftUI

struct YeniIlanView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var store = FirestoreManager()
    
    // Form State Değişkenleri
    @State private var hayvanAdi = ""
    @State private var seciliTur = "Kedi"
    @State private var seciliKategori = "🏠 Acil Yuva"
    @State private var aciliyetDurumu = "Normal"
    @State private var konum = "Ataşehir"
    @State private var aciklama = ""
    @State private var iletisimNo = "0215 555 55 55"
    @State private var etiketler = ""
    
    let temaMavisi = Color(red: 0.54, green: 0.81, blue: 0.94)
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Genel Bilgiler")) {
                    TextField("Hayvanın adı", text: $hayvanAdi)
                    
                    Picker("Tür", selection: $seciliTur) {
                        Text("Kedi").tag("Kedi")
                        Text("Köpek").tag("Köpek")
                    }
                    .pickerStyle(.segmented)
                    
                    Picker("Kategori", selection: $seciliKategori) {
                        Text("🔍 Kayıp & Bulunan").tag("🔍 Kayıp & Bulunan")
                        Text("🏠 Acil Yuva").tag("🏠 Acil Yuva")
                        Text("🩹 Tedavi Takibi").tag("🩹 Tedavi Takibi")
                    }
                    
                    Picker("Aciliyet", selection: $aciliyetDurumu) {
                        Text("Normal").tag("Normal")
                        Text("Yüksek").tag("Yüksek")
                        Text("Kritik").tag("Kritik")
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("Konum & Açıklama")) {
                    TextField("Konum (Örn: Ataşehir)", text: $konum)
                    TextEditor(text: $aciklama)
                        .frame(height: 80)
                        .overlay(
                            Group {
                                if aciklama.isEmpty {
                                    Text("Açıklama girin...")
                                        .foregroundColor(.gray.opacity(0.5))
                                        .padding(.leading, 5)
                                        .padding(.top, 8)
                                    Spacer()
                                }
                            },
                            alignment: .topLeading
                        )
                }
                
                Section(header: Text("İletişim")) {
                    TextField("Telefon Numarası", text: $iletisimNo)
                        .keyboardType(.phonePad)
                }
                
                Section(header: Text("Etiketler")) {
                    TextField("Dfdsa", text: $etiketler)
                    Text("Virgülle ayırın")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Yeni İlan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                    .foregroundColor(.red)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kaydet") {
                        // Boş başlık girişini engellemek için fallback lojiği
                        let ilanBasligi = hayvanAdi.isEmpty ? "\(seciliTur) İlanı (\(konum))" : haystackIsmi(hayvanAdi)
                        let ilanRengi = aciklama.isEmpty ? "Renk belirtilmedi." : aciklama
                        
                        // Güncellenen FirestoreManager fonksiyonunu tetikliyoruz
                        store.ilanEkle(baslik: ilanBasligi, tur: seciliTur, renk: ilanRengi) { basarili -> Void in
                            // Veri yazma işlemi tetiklendiği an (çevrimdışı mod açık olduğu için anında true döner) sayfayı kapatıyoruz
                            DispatchQueue.main.async {
                                dismiss()
                            }
                        }
                    }
                    .fontWeight(.bold)
                    .foregroundColor(temaMavisi)
                }
            }
        }
    }
    
    // Küçük bir yardımcı fonksiyon (Hayvan adı temizleme)
    private func haystackIsmi(_ isim: String) -> String {
        return isim.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
