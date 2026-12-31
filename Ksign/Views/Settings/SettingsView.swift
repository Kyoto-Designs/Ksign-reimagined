//
//  SettingsView.swift
//  Feather
//
//  Created by samara on 10.04.2025.
//

import SwiftUI
import NimbleViews

// MARK: - View
struct SettingsView: View {
    @AppStorage("feather.selectedCert") private var _storedSelectedCert: Int = 0
    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \CertificatePair.date, ascending: false)],
        animation: .snappy
    ) private var _certificates: FetchedResults<CertificatePair>
    
    private var selectedCertificate: CertificatePair? {
        guard
            _storedSelectedCert >= 0,
            _storedSelectedCert < _certificates.count
        else {
            return nil
        }
        return _certificates[_storedSelectedCert]
    }
    
    
	private let _donationsUrl = "https://github.com/sponsors/nyasami"
	private let _githubUrl = "https://github.com/nyasami/ksign"
    private let _discordUrl = "https://discord.gg/sfbZfQzVdQ"
	// MARK: Body
    var body: some View {
		NBNavigationView(.localized("Settings")) {
			Form {
//				#if !NIGHTLY && !DEBUG
				SettingsDonationCellView(site: _donationsUrl)
//				#endif
				
				_feedback()
				
				Section {
                    NavigationLink(destination: AppIconView()) {
                        HStack(spacing: 12) { KRSettingsIcon(systemName: "app.badge", color: .purple); Text(.localized("App Icon")) }
                    }
					NavigationLink(destination: AppearanceView()) {
                        HStack(spacing: 12) { KRSettingsIcon(systemName: "paintbrush.fill", color: .pink); Text(.localized("Appearance")) }
                    }
				}
                
                NBSection(.localized("Certificates")) {
                    
                    if let cert = selectedCertificate {
                        CertificatesCellView(cert: cert)
                    } else {
                        Text(.localized("No Certificate"))
                            .font(.footnote)
                            .foregroundColor(.disabled())
                    }
                    NavigationLink(destination: CertificatesView()) {
                        HStack(spacing: 12) { KRSettingsIcon(systemName: "signature", color: .blue); Text(.localized("Certificates")) }
                    }
                 
                } footer: {
                    Text(.localized("Add and manage certificates used for signing applications."))
                }
				
				NBSection(.localized("Features")) {
                    NavigationLink(destination: LogsView(manager: LogsManager.shared)) {
                        HStack(spacing: 12) { KRSettingsIcon(systemName: "apple.terminal.fill", color: .gray); Text(.localized("Logs")) }
                    }
					NavigationLink(destination: AppFeaturesView()) {
                        HStack(spacing: 12) { KRSettingsIcon(systemName: "sparkles", color: .orange); Text(.localized("App Features")) }
                    }
					NavigationLink(destination: ConfigurationView()) {
                        HStack(spacing: 12) { KRSettingsIcon(systemName: "gearshape.fill", color: .indigo); Text(.localized("Signing Options")) }
                    }
					NavigationLink(destination: ArchiveView()) {
                        HStack(spacing: 12) { KRSettingsIcon(systemName: "archivebox.fill", color: .brown); Text(.localized("Archive & Extraction")) }
                    }
					NavigationLink(destination: InstallationView()) {
                        HStack(spacing: 12) { KRSettingsIcon(systemName: "server.rack", color: .teal); Text(.localized("Installation")) }
                    }
				}
				
				_directories()
                
                Section {
                    NavigationLink(destination: ResetView()) {
                        HStack(spacing: 12) { KRSettingsIcon(systemName: "trash.fill", color: .red); Text(.localized("Reset")) }
                    }
                } footer: {
                    Text("Reset the applications sources, certificates, apps, and general contents.")
                }

            }
        }
    }
}

// MARK: - View extension
extension SettingsView {
	@ViewBuilder
	private func _feedback() -> some View {
		Section {
			NavigationLink(destination: AboutNyaView()) {
                HStack(spacing: 12) { KRSettingsIcon(systemName: "info.circle.fill", color: .cyan); Text(.localized("About")) }
            }
			Button(.localized("Telegram Channel"), systemImage: "paperplane.circle") {
				UIApplication.open("https://t.me/KhoinDNS")
			}
			Button(.localized("GitHub Repository"), systemImage: "safari") {
				UIApplication.open(_githubUrl)
			}
            Button(.localized("Discord Server"), systemImage: "safari") {
                UIApplication.open(_discordUrl)
            }
		}
	}
	
	@ViewBuilder
	private func _directories() -> some View {
		NBSection(.localized("Misc")) {
			Button(.localized("Open Documents"), systemImage: "folder") {
				UIApplication.open(URL.documentsDirectory.toSharedDocumentsURL()!)
			}
			Button(.localized("Open Archives"), systemImage: "folder") {
				UIApplication.open(FileManager.default.archives.toSharedDocumentsURL()!)
			}
		} footer: {
			Text(.localized("All of Ksign files except certificates are contained in the documents directory, here are some quick links to these."))
		}
	}
}
