import SwiftUI

struct WelcomeView: View {
    var onContinue: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#FFF8F0"), Color(hex: "#FFE8D0")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                Spacer()

                // Başlık
                VStack(spacing: 6) {
                    Text("PawsRadar")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#3D2C1E"))

                    Text("🐾 Patili Dostunun Radarı")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(hex: "#8B6347"))
                }

                Spacer().frame(height: 40)

                // Kedi ve köpek illüstrasyonu
                ZStack {
                    Circle()
                        .fill(Color(hex: "#FFD4A8").opacity(0.5))
                        .frame(width: 260, height: 260)

                    HStack(spacing: -30) {
                        // Kedi
                        VStack(spacing: 0) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 50)
                                    .fill(Color(hex: "#E8C9A0"))
                                    .frame(width: 90, height: 100)

                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(hex: "#E8C9A0"))
                                    .frame(width: 18, height: 50)
                                    .offset(x: 40, y: 20)
                                    .rotationEffect(.degrees(30))
                            }

                            ZStack {
                                Circle()
                                    .fill(Color(hex: "#E8C9A0"))
                                    .frame(width: 80, height: 80)

                                Triangle()
                                    .fill(Color(hex: "#E8C9A0"))
                                    .frame(width: 20, height: 22)
                                    .offset(x: -22, y: -38)

                                Triangle()
                                    .fill(Color(hex: "#E8C9A0"))
                                    .frame(width: 20, height: 22)
                                    .offset(x: 22, y: -38)

                                Triangle()
                                    .fill(Color(hex: "#FFB6C1"))
                                    .frame(width: 10, height: 12)
                                    .offset(x: -22, y: -38)

                                Triangle()
                                    .fill(Color(hex: "#FFB6C1"))
                                    .frame(width: 10, height: 12)
                                    .offset(x: 22, y: -38)

                                HStack(spacing: 18) {
                                    Ellipse()
                                        .fill(Color(hex: "#4A9E6B"))
                                        .frame(width: 14, height: 18)
                                    Ellipse()
                                        .fill(Color(hex: "#4A9E6B"))
                                        .frame(width: 14, height: 18)
                                }
                                .offset(y: -5)

                                Triangle()
                                    .fill(Color(hex: "#FFB6C1"))
                                    .frame(width: 8, height: 6)
                                    .offset(y: 8)
                            }
                            .offset(y: -10)

                            CatTail()
                                .stroke(Color(hex: "#E8C9A0"), lineWidth: 10)
                                .frame(width: 50, height: 60)
                                .offset(x: -45, y: -20)
                        }
                        .offset(y: 20)

                        // Golden köpek
                        VStack(spacing: 0) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 50)
                                    .fill(Color(hex: "#C8860A"))
                                    .frame(width: 100, height: 110)

                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(hex: "#C8860A"))
                                    .frame(width: 18, height: 55)
                                    .offset(x: -42, y: 15)
                                    .rotationEffect(.degrees(-25))
                            }

                            ZStack {
                                Circle()
                                    .fill(Color(hex: "#C8860A"))
                                    .frame(width: 88, height: 88)

                                Ellipse()
                                    .fill(Color(hex: "#A06800"))
                                    .frame(width: 28, height: 42)
                                    .offset(x: -36, y: 5)
                                    .rotationEffect(.degrees(-10))

                                Ellipse()
                                    .fill(Color(hex: "#A06800"))
                                    .frame(width: 28, height: 42)
                                    .offset(x: 36, y: 5)
                                    .rotationEffect(.degrees(10))

                                Ellipse()
                                    .fill(Color(hex: "#E8A020"))
                                    .frame(width: 50, height: 20)
                                    .offset(y: -30)

                                HStack(spacing: 20) {
                                    Circle()
                                        .fill(Color(hex: "#3D2C1E"))
                                        .frame(width: 14, height: 14)
                                        .overlay(
                                            Circle()
                                                .fill(.white)
                                                .frame(width: 4, height: 4)
                                                .offset(x: 3, y: -3)
                                        )
                                    Circle()
                                        .fill(Color(hex: "#3D2C1E"))
                                        .frame(width: 14, height: 14)
                                        .overlay(
                                            Circle()
                                                .fill(.white)
                                                .frame(width: 4, height: 4)
                                                .offset(x: 3, y: -3)
                                        )
                                }
                                .offset(y: -5)

                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(hex: "#3D2C1E"))
                                    .frame(width: 18, height: 12)
                                    .offset(y: 10)

                                Arc()
                                    .stroke(Color(hex: "#3D2C1E"), lineWidth: 2)
                                    .frame(width: 20, height: 10)
                                    .offset(y: 22)

                                Ellipse()
                                    .fill(Color(hex: "#FF6B8A"))
                                    .frame(width: 12, height: 10)
                                    .offset(y: 28)
                            }
                            .offset(y: -10)
                        }
                    }

                    Text("❤️")
                        .font(.system(size: 22))
                        .offset(x: 5, y: -110)
                }
                .frame(height: 280)

                Spacer().frame(height: 40)

                VStack(spacing: 10) {
                    Text("Kayıp dostlarını bul.")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: "#3D2C1E"))

                    Text("Yakınındaki kayıp ve sahipsiz\nhayvanları haritada keşfet.")
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "#8B6347"))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }

                Spacer().frame(height: 50)

                // Devam butonu
                Button(action: onContinue) {
                    HStack(spacing: 10) {
                        Text("🐾")
                        Text("Devam etmek için tıklayın")
                            .font(.system(size: 18, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#E8821A"), Color(hex: "#C8600A")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: Color(hex: "#C8600A").opacity(0.4), radius: 10, y: 5)
                }
                .padding(.horizontal, 32)

                Spacer()
            }
        }
    }
}

// MARK: - Yardımcı Şekiller

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.closeSubpath()
        }
    }
}

struct Arc: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.minY),
                control: CGPoint(x: rect.midX, y: rect.maxY)
            )
        }
    }
}

struct CatTail: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addCurve(
                to: CGPoint(x: rect.minX, y: rect.minY),
                control1: CGPoint(x: rect.maxX, y: rect.midY),
                control2: CGPoint(x: rect.minX, y: rect.midY)
            )
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

#Preview {
    WelcomeView(onContinue: {})
}
