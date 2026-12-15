import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: BlinkMoveViewModel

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
        .accentColor(Color(red: 0.06, green: 0.73, blue: 0.51))
        .preferredColorScheme(.dark)
    }
}
