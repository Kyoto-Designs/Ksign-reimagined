//
//  KRTheme.swift
//  Ksign Reimagined
//
//  Customizable theme system: presets, custom accent, aurora background,
//  corner radius and glass cards. Purely visual — signing is untouched.
//

import SwiftUI
import UIKit

// MARK: - Presets

struct KRPreset: Identifiable {
    let id: Int
    let name: String
    let accent: Color
    let secondary: Color
    let uiAccent: UIColor
}

enum KRTheme {
    static let presetKey = "Reimagined.themePreset"
    static let customHexKey = "Reimagined.customAccentHex"
    static let backgroundKey = "Reimagined.backgroundStyle"
    static let radiusKey = "Reimagined.cornerRadius"
    static let glassKey = "Reimagined.glassCards"
    static let auroraKey = "Reimagined.auroraIntensity"

    /// 0 = Classic (uses the original Feather accent picker)
    static let presets: [KRPreset] = [
        KRPreset(id: 1, name: "Rosa",
                 accent: Color(red: 1.0, green: 0.44, blue: 0.68),
                 secondary: Color(red: 0.55, green: 0.36, blue: 1.0),
                 uiAccent: UIColor(red: 1.0, green: 0.44, blue: 0.68, alpha: 1)),
        KRPreset(id: 2, name: "Ocean",
                 accent: Color(red: 0.16, green: 0.62, blue: 1.0),
                 secondary: Color(red: 0.10, green: 0.85, blue: 0.80),
                 uiAccent: UIColor(red: 0.16, green: 0.62, blue: 1.0, alpha: 1)),
        KRPreset(id: 3, name: "Sunset",
                 accent: Color(red: 1.0, green: 0.52, blue: 0.25),
                 secondary: Color(red: 1.0, green: 0.30, blue: 0.55),
                 uiAccent: UIColor(red: 1.0, green: 0.52, blue: 0.25, alpha: 1)),
        KRPreset(id: 4, name: "Mint",
                 accent: Color(red: 0.20, green: 0.85, blue: 0.55),
                 secondary: Color(red: 0.15, green: 0.70, blue: 0.95),
                 uiAccent: UIColor(red: 0.20, green: 0.85, blue: 0.55, alpha: 1)),
        KRPreset(id: 5, name: "Violet",
                 accent: Color(red: 0.58, green: 0.36, blue: 1.0),
                 secondary: Color(red: 1.0, green: 0.44, blue: 0.85),
                 uiAccent: UIColor(red: 0.58, green: 0.36, blue: 1.0, alpha: 1)),
        KRPreset(id: 6, name: "Mono",
                 accent: Color(red: 0.62, green: 0.66, blue: 0.74),
                 secondary: Color(red: 0.35, green: 0.38, blue: 0.46),
                 uiAccent: UIColor(red: 0.62, green: 0.66, blue: 0.74, alpha: 1)),
    ]

    static var presetID: Int {
        UserDefaults.standard.object(forKey: presetKey) as? Int ?? 1
    }

    static var preset: KRPreset? {
        presets.first { $0.id == presetID }
    }

    static var customColor: Color {
        let hex = UserDefaults.standard.string(forKey: customHexKey) ?? "FF6FAE"
        return Color(krHex: hex)
    }

    static var customUIColor: UIColor {
        UIColor(customColor)
    }

    /// Secondary gradient partner for the current theme.
    static var secondaryColor: Color {
        if presetID == 7 { return customColor.opacity(0.65) }
        return preset?.secondary ?? AccentColorManager.shared.currentAccentColor.opacity(0.65)
    }

    static var cornerRadius: CGFloat {
        let v = UserDefaults.standard.object(forKey: radiusKey) as? Double ?? 20
        return CGFloat(min(max(v, 8), 32))
    }

    static var glassCards: Bool {
        UserDefaults.standard.object(forKey: glassKey) as? Bool ?? true
    }
}

// MARK: - Color hex

extension Color {
    init(krHex hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    var krHexString: String {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "%02X%02X%02X",
                      Int((r * 255).rounded()),
                      Int((g * 255).rounded()),
                      Int((b * 255).rounded()))
    }
}

// MARK: - Aurora background

struct KRAuroraBackground: View {
    @AppStorage(KRTheme.backgroundKey) private var _style: Int = 0
    @AppStorage(KRTheme.auroraKey) private var _intensity: Double = 0.55
    @AppStorage(KRTheme.presetKey) private var _preset: Int = 1
    @AppStorage(KRTheme.customHexKey) private var _customHex: String = "FF6FAE"
    @Environment(\.colorScheme) private var _scheme

    var body: some View {
        ZStack {
            Color(uiColor: .systemBackground)
            if _style == 0 {
                // Aurora: two soft colour fields the glass can refract.
                Circle()
                    .fill(AccentColorManager.shared.currentAccentColor)
                    .frame(width: 420, height: 420)
                    .blur(radius: 110)
                    .opacity((_scheme == .dark ? 0.50 : 0.34) * _intensity + 0.08)
                    .offset(x: -140, y: -320)
                Circle()
                    .fill(KRTheme.secondaryColor)
                    .frame(width: 460, height: 460)
                    .blur(radius: 120)
                    .opacity((_scheme == .dark ? 0.42 : 0.28) * _intensity + 0.06)
                    .offset(x: 160, y: 340)
            } else if _style == 1 {
                AccentColorManager.shared.currentAccentColor
                    .opacity(_scheme == .dark ? 0.10 : 0.07)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - Glass card

struct KRGlassCard: ViewModifier {
    @AppStorage(KRTheme.radiusKey) private var _radius: Double = 20
    @AppStorage(KRTheme.glassKey) private var _glass: Bool = true

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: CGFloat(_radius), style: .continuous)
        return content
            .background {
                if _glass {
                    shape.fill(.ultraThinMaterial)
                } else {
                    shape.fill(Color(uiColor: .secondarySystemGroupedBackground))
                }
            }
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.35), .white.opacity(0.05)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            }
            .clipShape(shape)
    }
}

extension View {
    func krGlassCard() -> some View { modifier(KRGlassCard()) }
}

// MARK: - Settings icon square (iOS Settings style)

struct KRSettingsIcon: View {
    let systemName: String
    let color: Color

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 30, height: 30)
            .background(
                LinearGradient(colors: [color, color.opacity(0.72)],
                               startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
    }
}
