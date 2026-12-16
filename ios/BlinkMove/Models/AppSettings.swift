import Foundation

enum AppThemeMode: String, Codable, CaseIterable, Identifiable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return "Theo hệ thống (Mặc định)"
        case .light: return "Giao diện sáng"
        case .dark: return "Giao diện tối"
        }
    }
}

enum NotificationSoundMode: String, Codable, CaseIterable, Identifiable {
    case gentleChime = "gentle"
    case systemDefault = "system"
    case silent = "silent"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .gentleChime: return "Chuông dịu (BlinkMove)"
        case .systemDefault: return "Chuông mặc định iOS"
        case .silent: return "Im lặng (Chỉ rung Mi Band)"
        }
    }
}

struct CyclePresetItem: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let workMinutes: Double
    let breakMinutes: Double

    static let all: [CyclePresetItem] = [
        CyclePresetItem(id: "balanced", name: "Cân bằng", subtitle: "25p / 3p", workMinutes: 25, breakMinutes: 3),
        CyclePresetItem(id: "office", name: "Văn phòng", subtitle: "30p / 3p", workMinutes: 30, breakMinutes: 3),
        CyclePresetItem(id: "eye20", name: "Chuyên mắt", subtitle: "20p / 30s", workMinutes: 20, breakMinutes: 0.5),
        CyclePresetItem(id: "pomodoro", name: "Pomodoro", subtitle: "25p / 5p", workMinutes: 25, breakMinutes: 5)
    ]
}

struct AppSettings: Codable, Equatable {
    var selectedPresetId: String = "balanced"
    var workMinutes: Double = 25.0
    var breakMinutes: Double = 3.0

    var enableMidCycleMicroBlink: Bool = true
    var midCycleMicroBlinkMinute: Double = 15.0

    var enableEyeDropReminders: Bool = true
    var eyeDropTimes: [String] = ["07:00", "11:30", "16:30", "21:00"]
    var eyeDropNote: String = "Novotane Ultra"

    var soundMode: NotificationSoundMode = .gentleChime
    var themeMode: AppThemeMode = .system

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        selectedPresetId = try c.decodeIfPresent(String.self, forKey: .selectedPresetId) ?? "balanced"
        workMinutes = try c.decodeIfPresent(Double.self, forKey: .workMinutes) ?? 25.0
        breakMinutes = try c.decodeIfPresent(Double.self, forKey: .breakMinutes) ?? 3.0
        enableMidCycleMicroBlink = try c.decodeIfPresent(Bool.self, forKey: .enableMidCycleMicroBlink) ?? true
        midCycleMicroBlinkMinute = try c.decodeIfPresent(Double.self, forKey: .midCycleMicroBlinkMinute) ?? 15.0
        enableEyeDropReminders = try c.decodeIfPresent(Bool.self, forKey: .enableEyeDropReminders) ?? true
        eyeDropTimes = try c.decodeIfPresent([String].self, forKey: .eyeDropTimes) ?? ["07:00", "11:30", "16:30", "21:00"]
        eyeDropNote = try c.decodeIfPresent(String.self, forKey: .eyeDropNote) ?? "Novotane Ultra"
        soundMode = try c.decodeIfPresent(NotificationSoundMode.self, forKey: .soundMode) ?? .gentleChime
        themeMode = try c.decodeIfPresent(AppThemeMode.self, forKey: .themeMode) ?? .system
    }

    static func load() -> AppSettings {
        guard let data = UserDefaults.standard.data(forKey: "bm_settings_v1"),
              let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) else {
            return AppSettings()
        }
        return decoded.normalized()
    }

    func save() {
        let clean = normalized()
        if let data = try? JSONEncoder().encode(clean) {
            UserDefaults.standard.set(data, forKey: "bm_settings_v1")
        }
    }

    func normalized() -> AppSettings {
        var copy = self
        copy.workMinutes = min(max(copy.workMinutes, 1), 180)
        copy.breakMinutes = min(max(copy.breakMinutes, 0.5), 60)
        copy.midCycleMicroBlinkMinute = min(max(copy.midCycleMicroBlinkMinute, 1), 120)
        copy.eyeDropTimes = Array(Set(copy.eyeDropTimes)).sorted()
        if copy.eyeDropNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            copy.eyeDropNote = "Novotane Ultra"
        }
        return copy
    }
}
