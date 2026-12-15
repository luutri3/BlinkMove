import Foundation

enum CyclePhase: Equatable {
    case idle
    case working
    case onBreak
}

struct ActiveCycleSnapshot: Codable, Equatable {
    var cycleId: String
    var workStartDate: Date
    var workEndDate: Date
    var breakEndDate: Date
    var microBlinkDate: Date?
    var microBlinkCounted: Bool = false

    static func load() -> ActiveCycleSnapshot? {
        guard let data = UserDefaults.standard.data(forKey: "bm_active_cycle_v1"),
              let decoded = try? JSONDecoder().decode(ActiveCycleSnapshot.self, from: data) else {
            return nil
        }
        return decoded
    }

    static func save(_ snapshot: ActiveCycleSnapshot?) {
        if let snapshot, let data = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(data, forKey: "bm_active_cycle_v1")
        } else {
            UserDefaults.standard.removeObject(forKey: "bm_active_cycle_v1")
        }
    }
}
