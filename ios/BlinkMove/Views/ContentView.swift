import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: BlinkMoveViewModel

    private var preferredScheme: ColorScheme? {
        switch viewModel.settings.themeMode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var body: some View {
        TabView {
            TimerView()
                .tabItem {
                    Label("Chu kỳ", systemImage: "eye")
                }

            EyeDropsStatsView()
                .tabItem {
                    Label("Nhỏ mắt", systemImage: "drop.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Cài đặt", systemImage: "gearshape.fill")
                }
        }
        .accentColor(Color(red: 0.02, green: 0.59, blue: 0.41))
        .preferredColorScheme(preferredScheme)
    }
}
