import Foundation

struct DailyStats: Codable, Equatable {
    var dateKey: String
    var completedCycles: Int = 0
    var completedMicroBlinks: Int = 0
    var waterCups: Int = 0
    var waterGoal: Int = 8
    var eyeDropsCount: Int = 0
    var lastCountedCycleId: String = ""

    static func todayKey(for date: Date = Date()) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    static func load() -> DailyStats {
        let today = todayKey()
        guard let data = UserDefaults.standard.data(forKey: "bm_stats_v1"),
              var decoded = try? JSONDecoder().decode(DailyStats.self, from: data) else {
            return DailyStats(dateKey: today)
        }
        if decoded.dateKey != today {
            decoded = DailyStats(dateKey: today)
            decoded.save()
        }
        return decoded
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: "bm_stats_v1")
        }
    }

    mutating func ensureToday() {
        let today = Self.todayKey()
        if dateKey != today {
            self = DailyStats(dateKey: today)
        }
    }
}
