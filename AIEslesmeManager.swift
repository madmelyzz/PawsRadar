import Foundation
import UIKit
import Combine
struct AIEslesmeSonuc {
    let tahminEtiketi: String
    let eslesenIlanlar: [KayipIlan]
}

class AIEslesmeManager: ObservableObject {
    @Published var analizEdiliyor: Bool = false
    @Published var sonuclar: AIEslesmeSonuc? = nil

    func patiyiAnalizEt(uiImage: UIImage, mevcutIlanlar: [KayipIlan]) {
        analizEdiliyor = true
        sonuclar = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.sonuclar = AIEslesmeSonuc(
                tahminEtiketi: "Kedi - Tekir",
                eslesenIlanlar: mevcutIlanlar
            )
            self.analizEdiliyor = false
        }
    }

    func temizle() {
        sonuclar = nil
        analizEdiliyor = false
    }
}
