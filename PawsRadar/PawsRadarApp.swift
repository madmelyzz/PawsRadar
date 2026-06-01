import SwiftUI
import FirebaseCore
import FirebaseMessaging
import UserNotifications

// MARK: - Firebase Bildirim Yönetim Merkezi (AppDelegate)
class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {
    
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        // 1. Firebase Altyapısını Başlatıyoruz
        FirebaseApp.configure()
        
        // 2. Kullanıcıdan Bildirim İzni İstiyoruz
        UNUserNotificationCenter.current().delegate = self
        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(options: authOptions) { granted, error in
            if granted {
                print("🎉 Harika! Kullanıcı bildirim iznini onayladı.")
            } else {
                print("⚠️ Kullanıcı bildirim izni vermedi.")
            }
        }
        
        application.registerForRemoteNotifications()
        
        // 3. Bildirim Delege Atamasını Firebase'e bağlıyoruz
        Messaging.messaging().delegate = self
        
        return true
    }
    
    // Apple APNs Güvenlik Jetonu Alındığında Tetiklenir
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }
    
    // Firebase Bildirim Token'ı Üretildiğinde Tetiklenir (Bu telefonun adresidir)
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("📱 Üretilen Benzersiz Firebase FCM Token: \(fcmToken ?? "")")
    }
    
    // Uygulama açıkken bildirim gelirse yukarıdan şerit olarak düşmesini sağlar
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([[.banner, .sound, .badge]])
    }
}

// MARK: - Uygulamanın Ana Giriş Noktası
@main
struct PawsRadarApp: App {
    // Hazırladığımız AppDelegate yapısını SwiftUI mimarisine bağlıyoruz
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // Kullanıcının giriş durumunu takip eden anahtarımız
    @State private var kullaniciGirisYapti = false
    
    var body: some Scene {
        WindowGroup {
            if kullaniciGirisYapti {
                // Giriş başarılı olunca açılacak olan ana sayfanız
                ContentView()
            } else {
                // Giriş başarılı olduğunda süslü parantez içi çalışır ve anahtarı true yapar
                AuthView(onGirisBasarili: {
                    withAnimation {
                        kullaniciGirisYapti = true
                    }
                })
            }
        }
    }
}
