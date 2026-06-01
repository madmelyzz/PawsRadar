import SwiftUI
import FirebaseAuth

struct AuthView: View {
    // MARK: - Durum Değişkenleri (State)
    @State private var email = ""
    @State private var sifre = ""
    @State private var isim = ""
    @State private var kayitMi = false
    @State private var yukleniyor = false
    @State private var hata = ""
    
    // Giriş başarılı olduğunda PawsRadarApp.swift içinden tetiklenecek kapatıcı aksiyon
    var onGirisBasarili: () -> Void
    
    var body: some View {
        ZStack {
            // Arka Plan Rengi (Bebek Mavisi Tasarıma Uyumlu Açık Ton)
            Color(hex: "#F9F6F0")
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                // MARK: - Logo ve Başlık Alanı
                VStack(spacing: 8) {
                    Text("🐾")
                        .font(.system(size: 60))
                    Text("PawsRadar")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#3D2C1E"))
                    Text(kayitMi ? "Hesap Oluştur" : "Giriş Yap")
                        .font(.subheadline)
                        .foregroundColor(Color(hex: "#8B6347"))
                }
                
                // MARK: - Giriş / Kayıt Form Alanı
                VStack(spacing: 14) {
                    if kayitMi {
                        TextField("Adın", text: $isim)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 5)
                    }
                    
                    TextField("E-posta", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 5)
                    
                    SecureField("Şifre", text: $sifre)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 5)
                    
                    // MARK: - Dinamik Hata Mesajı Gösterimi
                    if !hata.isEmpty {
                        Text(hata)
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
                .padding(.horizontal, 24)
                
                // MARK: - Ana Tetikleyici Buton (Giriş Yap / Kayıt Ol)
                Button(action: {
                    if kayitMi {
                        kayitOl()
                    } else {
                        girisYap()
                    }
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(hex: "#E8821A"))
                        
                        if yukleniyor {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text(kayitMi ? "Kayıt Ol" : "Giriş Yap")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    }
                    .frame(height: 52)
                }
                .disabled(yukleniyor) // Tıklanınca buton kilitlenir, mükerrer istekleri önler
                .padding(.horizontal, 32)
                
                // MARK: - Giriş/Kayıt Modu Değiştirme Butonu
                Button(action: {
                    withAnimation {
                        kayitMi.toggle()
                        hata = "" // Mod değişince eski hatayı temizle
                    }
                }) {
                    Text(kayitMi ? "Zaten hesabın var mı? Giriş yap" : "Hesabın yok mu? Kayıt ol")
                        .font(.subheadline)
                        .foregroundColor(Color(hex: "#E8821A"))
                }
                
                Spacer()
            }
        }
    }
    
    // MARK: - Firebase Giriş Lojiği (Güvenli ve Asenkron)
    func girisYap() {
        hata = ""
        yukleniyor = true
        
        Task {
            do {
                let result = try await Auth.auth().signIn(withEmail: email, password: sifre)
                
                // Başarılı sonucu ana arayüze (Main Actor) güvenle aktarıyoruz
                await MainActor.run {
                    yukleniyor = false
                    print("🎉 Giriş Başarılı! Kullanıcı ID: \(result.user.uid)")
                    onGirisBasarili()
                }
            } catch {
                // Hata durumunda yükleniyor kesinlikle kapanır ve kilit çözülür
                await MainActor.run {
                    yukleniyor = false
                    self.hata = hataMetni(error)
                    print("❌ FİREBASE GİRİŞ HATASI: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - Firebase Kayıt Lojiği
    func kayitOl() {
        hata = ""
        guard !isim.isEmpty else {
            hata = "Lütfen adını gir."
            return
        }
        
        yukleniyor = true
        
        Task {
            do {
                let result = try await Auth.auth().createUser(withEmail: email, password: sifre)
                
                await MainActor.run {
                    yukleniyor = false
                    print("🎉 Kayıt Başarılı! Yeni Kullanıcı ID: \(result.user.uid)")
                    onGirisBasarili()
                }
            } catch {
                await MainActor.run {
                    yukleniyor = false
                    self.hata = hataMetni(error)
                    print("❌ FİREBASE KAYIT HATASI: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - Yardımcı Hata Dönüştürücü (Jüri Dostu)
    func hataMetni(_ error: Error) -> String {
        // Firebase'in ham İngilizce hatalarını kullanıcı dostu Türkçe metinlere çevirir
        let nsError = error as NSError
        switch nsError.code {
        case 17007: // AuthErrorCode.emailAlreadyInUse
            return "Bu e-posta adresi başka bir hesap tarafından kullanılıyor."
        case 17009: // AuthErrorCode.wrongPassword
            return "Hatalı şifre girdiniz. Lütfen tekrar deneyin."
        case 17011: // AuthErrorCode.userNotFound
            return "Bu e-posta adresine kayıtlı kullanıcı bulunamadı."
        case 17020: // AuthErrorCode.networkError
            return "İnternet bağlantısı kurulamadı. Lütfen ağınızı kontrol edin."
        default:
            return error.localizedDescription
        }
    }
}


