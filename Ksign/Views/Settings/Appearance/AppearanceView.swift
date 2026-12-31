//
//  AppearanceView.swift
//  Ksign Reimagined
//
//  Theme studio: live preview, presets, custom colour, aurora background,
//  corner radius and glass cards — on top of the original options.
//

import SwiftUI
import NimbleViews

struct AppearanceView: View {
    @AppStorage("Feather.userInterfaceStyle") private var _userIntefacerStyle: Int = UIUserInterfaceStyle.unspecified.rawValue
    @AppStorage("Feather.libraryCellAppearance") private var _libraryCellAppearance: Int = 0
    @AppStorage("Feather.storeCellAppearance") private var _storeCellAppearance: Int = 1
    @AppStorage("Feather.accentColor") private var _selectedAccentColor: Int = 0

    @AppStorage(KRTheme.presetKey) private var _preset: Int = 1
    @AppStorage(KRTheme.customHexKey) private var _customHex: String = "FF6FAE"
    @AppStorage(KRTheme.backgroundKey) private var _background: Int = 0
    @AppStorage(KRTheme.radiusKey) private var _radius: Double = 20
    @AppStorage(KRTheme.glassKey) private var _glass: Bool = true
    @AppStorage(KRTheme.auroraKey) private var _aurora: Double = 0.55

    @StateObject private var accentColorManager = AccentColorManager.shared
    @State private var _customColor: Color = KRTheme.customColor

    private let _accentColors: [(name: String, color: Color)] = [
        (.localized("Default"), Color(red: 0x53/255, green: 0x94/255, blue: 0xF7/255)),
        (.localized("Cherry"), Color(red: 0xFF/255, green: 0x8B/255, blue: 0x92/255)),
        (.localized("Red"), .red), (.localized("Orange"), .orange),
        (.localized("Yellow"), .yellow), (.localized("Green"), .green),
        (.localized("Blue"), .blue), (.localized("Purple"), .purple),
        (.localized("Pink"), .pink), (.localized("Indigo"), .indigo),
        (.localized("Mint"), .mint), (.localized("Cyan"), .cyan),
        (.localized("Teal"), .teal)
    ]

    private var _accent: Color { accentColorManager.currentAccentColor }

    var body: some View {
        NBList(.localized("Appearance")) {
            Section {
                _preview()
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 6, leading: 4, bottom: 6, trailing: 4))
            }

            NBSection("Theme") {
                _presetGrid()
                ColorPicker("Custom colour", selection: $_customColor, supportsOpacity: false)
                    .onChange(of: _customColor) { newValue in
                        _customHex = newValue.krHexString
                        _preset = 7
                        accentColorManager.refreshTheme()
                    }
                if _preset == 0 {
                    _classicGrid()
                }
            }

            NBSection("Background") {
                Picker("Background", selection: $_background) {
                    Text("Aurora").tag(0)
                    Text("Tinted").tag(1)
                    Text("Plain").tag(2)
                }
                .pickerStyle(.segmented)
                if _background == 0 {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundStyle(_accent)
                        Slider(value: $_aurora, in: 0...1)
                            .tint(_accent)
                    }
                }
            }

            NBSection("Shape") {
                HStack {
                    Image(systemName: "rectangle.roundedtop")
                        .foregroundStyle(_accent)
                    Slider(value: $_radius, in: 8...32, step: 1)
                        .tint(_accent)
                    Text("\(Int(_radius))")
                        .font(.footnote.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .frame(width: 26, alignment: .trailing)
                }
                Toggle("Glass cards", isOn: $_glass)
                    .tint(_accent)
            }

            Section {
                Picker(.localized("Appearance"), selection: $_userIntefacerStyle) {
                    ForEach(UIUserInterfaceStyle.allCases.sorted(by: { $0.rawValue < $1.rawValue }), id: \.rawValue) { style in
                        Text(style.label).tag(style.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }

            NBSection(.localized("Sources")) {
                Picker(.localized("Store Cell Appearance"), selection: $_storeCellAppearance) {
                    Text(.localized("Standard")).tag(0)
                    Text(.localized("Big Description")).tag(1)
                }
                Picker(.localized("Library Cell Appearance"), selection: $_libraryCellAppearance) {
                    Text(.localized("Standard")).tag(0)
                    Text(.localized("Pill")).tag(1)
                }
            }
        }
        .onChange(of: _userIntefacerStyle) { value in
            if let style = UIUserInterfaceStyle(rawValue: value) {
                UIApplication.topViewController()?.view.window?.overrideUserInterfaceStyle = style
            }
        }
        .onChange(of: _preset) { _ in accentColorManager.refreshTheme() }
        .onChange(of: _selectedAccentColor) { _ in accentColorManager.refreshTheme() }
    }

    // MARK: - Live preview

    @ViewBuilder
    private func _preview() -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                if let icon = UIImage(named: Bundle.main.iconFileName ?? "") {
                    Image(uiImage: icon).appIconStyle(size: 54)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ksign Reimagined")
                        .font(.headline)
                    Text(Bundle.main.version)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("7d")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(_accent, in: Capsule())
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.12))
                    Capsule()
                        .fill(LinearGradient(colors: [_accent, KRTheme.secondaryColor],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * 0.68)
                }
            }
            .frame(height: 8)
            HStack(spacing: 10) {
                Label("Sign", systemImage: "signature")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(LinearGradient(colors: [_accent, KRTheme.secondaryColor],
                                                startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: RoundedRectangle(cornerRadius: CGFloat(_radius) * 0.7, style: .continuous))
                Label("Install", systemImage: "square.and.arrow.down")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(_accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(_accent.opacity(0.14),
                                in: RoundedRectangle(cornerRadius: CGFloat(_radius) * 0.7, style: .continuous))
            }
        }
        .padding(16)
        .krGlassCard()
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: _preset)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: _radius)
    }

    // MARK: - Presets

    @ViewBuilder
    private func _presetGrid() -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 12) {
            _presetCell(id: 0, name: "Classic",
                        colors: [Color(red: 0x53/255, green: 0x94/255, blue: 0xF7/255), .cyan])
            ForEach(KRTheme.presets) { preset in
                _presetCell(id: preset.id, name: preset.name,
                            colors: [preset.accent, preset.secondary])
            }
            _presetCell(id: 7, name: "Custom",
                        colors: [_customColor, _customColor.opacity(0.55)])
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func _presetCell(id: Int, name: String, colors: [Color]) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { _preset = id }
            accentColorManager.refreshTheme()
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: colors,
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 46, height: 46)
                        .shadow(color: colors[0].opacity(0.45), radius: 8, y: 3)
                    if _preset == id {
                        Image(systemName: "checkmark")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                    }
                }
                .overlay {
                    if _preset == id {
                        Circle().strokeBorder(colors[0], lineWidth: 2.5)
                            .frame(width: 54, height: 54)
                    }
                }
                .frame(width: 56, height: 56)
                Text(name)
                    .font(.caption2)
                    .foregroundStyle(_preset == id ? .primary : .secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func _classicGrid() -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 10) {
            ForEach(_accentColors.indices, id: \.self) { index in
                Button {
                    _selectedAccentColor = index
                    accentColorManager.refreshTheme()
                } label: {
                    ZStack {
                        Circle().fill(_accentColors[index].color)
                            .frame(width: 34, height: 34)
                        if _selectedAccentColor == index {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}
