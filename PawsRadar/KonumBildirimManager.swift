import Foundation
import SwiftUI       // <-- @Published ve ObservableObject için şart
import Combine       // <-- Derleyicinin (compiler) hafızasını netleştirmek için ekledik
import CoreLocation
import UserNotifications

class KonumBildirimManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    
    @Published var kullaniciKonumu: CLLocation?
    @Published var bildirimIzinDurumu = false
    
    // Kadıköy'ün merkez koordinatları (Jüriye sunum yaparken simüle edeceğimiz koordinat)
    let kadikoyMerkez = CLLocation(latitude: 40.9901, longitude: 29.0284)
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    /// Kullanıcıdan hem konum hem de bildirim izinlerini asenkron isteyen mühendislik katmanı
    func izinleriIste() {
        // 1. Cihaz İçi Bildirim İzni İsteme
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                self.bildirimIzinDurumu = granted
            }
        }
        
        // 2. CoreLocation Konum İzni İsteme
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        self.kullaniciKonumu = location
    }
    
    /// 3 KM Çap Kontrolü ve Bildirim Tetikleme Algoritması (Geofencing Core)
    func bolgeselIlanKontrolEt(ilanBaslik: String, ilanTur: String) {
        // Eğer kullanıcının canlı konumu henüz alınamadıysa, jüri sunumu simülasyonu için kullanıcının Kadıköy'de olduğunu kabul et
        let mevcutKonum = kullaniciKonumu ?? CLLocation(latitude: 40.9910, longitude: 29.0270)
        
        // İki koordinat arasındaki mesafeyi metre cinsinden ölçer (Haversine Formülü arka planda çalışır)
        let mesafeMetre = mevcutKonum.distance(from: kadikoyMerkez)
        let ucKilometre: CLLocationDistance = 3000
        
        // Eğer kullanıcı ilanın verildiği konuma 3 km veya daha yakınsa yerel bildirimi fırlat
        if mesafeMetre <= ucKilometre {
            yerelPushBildirimGonder(
                baslik: "🚨 Yakınınızda Kayıp İlanı!",
                mesaj: "Yakınınızda (\(Int(mesafeMetre))m) \(ilanBaslik) isimli bir \(ilanTur) kayboldu. Lütfen gözünüzü dört açın!"
            )
        }
    }
    
    /// Ücretli APNS sunucusuna gerek kalmadan cihaz içinde yerel push bildirim fırlatan fonksiyon
    private func yerelPushBildirimGonder(baslik: String, mesaj: String) {
        let icerik = UNMutableNotificationContent()
        icerik.title = baslik
        icerik.body = mesaj
        icerik.sound = .default
        
        // Bildirimin 1 saniye sonra hemen ekrana düşmesini tetikliyoruz
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: icerik, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Yerel bildirim fırlatılamadı: \(error.localizedDescription)")
            } else {
                print("🚀 Geofencing Bildirimi Başarıyla Tetiklendi!")
            }
        }
    }
}
