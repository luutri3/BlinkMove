import Combine
import Foundation
import UIKit

@MainActor
final class BlinkMoveViewModel: ObservableObject {
    @Published var settings: AppSettings {
        didSet {
            settings.save()
        }
    }

    @Published var stats: DailyStats {
        didSet {
            stats.save()
        }
    }

    @Published private(set) var phase: CyclePhase = .idle
    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var progressRatio: Double = 0
    @Published private(set) var microBlinkFired: Bool = false

    private var activeSnapshot: ActiveCycleSnapshot?
    private var cancellables = Set<AnyCancellable>()

    init() {
        let loadedSettings = AppSettings.load()
        self.settings = loadedSettings
        self.stats = DailyStats.load()
        self.activeSnapshot = ActiveCycleSnapshot.load()

        reconcileState()
        NotificationManager.shared.rescheduleDailyEyeDrops(settings: loadedSettings)

        Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.reconcileState()
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
            .sink { [weak self] _ in
                self?.reloadFromStorageAndReconcile()
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .blinkMoveStateDidUpdate)
            .sink { [weak self] _ in
                self?.reloadFromStorageAndReconcile()
            }
            .store(in: &cancellables)
    }

    func reloadFromStorageAndReconcile() {
        stats = DailyStats.load()
        activeSnapshot = ActiveCycleSnapshot.load()
        reconcileState()
        NotificationManager.shared.refreshAuthorizationStatus()
    }

    func startCycle() {
        Task {
            _ = await NotificationManager.shared.requestPermissionIfNeeded()
            beginCycleNow()
        }
    }

    private func beginCycleNow() {
        stats.ensureToday()
        let now = Date()
        let workSec = max(60, settings.workMinutes * 60.0)
        let breakSec = max(15, settings.breakMinutes * 60.0)

        let workEnd = now.addingTimeInterval(workSec)
        let breakEnd = workEnd.addingTimeInterval(breakSec)

        var microDate: Date?
        if settings.enableMidCycleMicroBlink && settings.workMinutes > settings.midCycleMicroBlinkMinute {
            microDate = now.addingTimeInterval(settings.midCycleMicroBlinkMinute * 60.0)
        }

        let snapshot = ActiveCycleSnapshot(
            cycleId: UUID().uuidString,
            workStartDate: now,
            workEndDate: workEnd,
            breakEndDate: breakEnd,
            microBlinkDate: microDate,
            microBlinkCounted: false
        )

        activeSnapshot = snapshot
        ActiveCycleSnapshot.save(snapshot)
        NotificationManager.shared.scheduleOneShotCycle(snapshot: snapshot, settings: settings)
        reconcileState()
    }

    func cancelCycle() {
        activeSnapshot = nil
        ActiveCycleSnapshot.save(nil)
        NotificationManager.shared.cancelCycleNotifications()
        reconcileState()
    }

    func snoozeBreak(minutes: Int = 5) {
        let now = Date()
        let workEnd = now.addingTimeInterval(Double(minutes) * 60.0)
        let breakEnd = workEnd.addingTimeInterval(max(15, settings.breakMinutes * 60.0))

        let snapshot = ActiveCycleSnapshot(
            cycleId: UUID().uuidString,
            workStartDate: now,
            workEndDate: workEnd,
            breakEndDate: breakEnd,
            microBlinkDate: nil,
            microBlinkCounted: true
        )

        activeSnapshot = snapshot
        ActiveCycleSnapshot.save(snapshot)
        NotificationManager.shared.scheduleOneShotCycle(snapshot: snapshot, settings: settings)
        reconcileState()
    }

    func finishBreakEarly() {
        if let snap = activeSnapshot, stats.lastCountedCycleId != snap.cycleId {
            stats.ensureToday()
            stats.completedCycles += 1
            stats.lastCountedCycleId = snap.cycleId
        }
        cancelCycle()
    }

    func applyPreset(_ preset: CyclePresetItem) {
        settings.selectedPresetId = preset.id
        settings.workMinutes = preset.workMinutes
        settings.breakMinutes = preset.breakMinutes
    }

    func addWaterCup() {
        stats.ensureToday()
        stats.waterCups += 1
    }

    func addEyeDropCount() {
        stats.ensureToday()
        stats.eyeDropsCount += 1
    }

    func addEyeDropTime(_ timeString: String) {
        if !settings.eyeDropTimes.contains(timeString) {
            settings.eyeDropTimes.append(timeString)
            settings.eyeDropTimes.sort()
            NotificationManager.shared.rescheduleDailyEyeDrops(settings: settings)
        }
    }

    func removeEyeDropTimes(at offsets: IndexSet) {
        settings.eyeDropTimes.remove(atOffsets: offsets)
        NotificationManager.shared.rescheduleDailyEyeDrops(settings: settings)
    }

    func refreshEyeDropSchedule() {
        NotificationManager.shared.rescheduleDailyEyeDrops(settings: settings)
    }

    func nextEyeDropTimeString() -> String? {
        guard settings.enableEyeDropReminders, !settings.eyeDropTimes.isEmpty else { return nil }
        let cal = Calendar.current
        let nowComps = cal.dateComponents([.hour, .minute], from: Date())
        let nowMinutes = (nowComps.hour ?? 0) * 60 + (nowComps.minute ?? 0)

        for t in settings.eyeDropTimes {
            let parts = t.split(separator: ":")
            if parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) {
                if h * 60 + m > nowMinutes {
                    return t
                }
            }
        }
        return settings.eyeDropTimes.first.map { "\($0) (ngày mai)" }
    }

    func formattedClock() -> String {
        let total = phase == .idle
            ? Int((settings.workMinutes * 60.0).rounded())
            : max(0, remainingSeconds)
        let m = total / 60
        let s = total % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func reconcileState() {
        stats.ensureToday()
        guard var snap = activeSnapshot else {
            phase = .idle
            remainingSeconds = Int((settings.workMinutes * 60.0).rounded())
            progressRatio = 0
            microBlinkFired = false
            return
        }

        let now = Date()

        if let microDate = snap.microBlinkDate, now >= microDate {
            microBlinkFired = true
            if !snap.microBlinkCounted {
                snap.microBlinkCounted = true
                activeSnapshot = snap
                ActiveCycleSnapshot.save(snap)
                stats.completedMicroBlinks += 1
            }
        } else {
            microBlinkFired = false
        }

        if now < snap.workEndDate {
            phase = .working
            let total = max(1.0, snap.workEndDate.timeIntervalSince(snap.workStartDate))
            let rem = max(0.0, snap.workEndDate.timeIntervalSince(now))
            remainingSeconds = Int(ceil(rem))
            progressRatio = min(max((total - rem) / total, 0.0), 1.0)
        } else if now < snap.breakEndDate {
            phase = .onBreak
            let total = max(1.0, snap.breakEndDate.timeIntervalSince(snap.workEndDate))
            let rem = max(0.0, snap.breakEndDate.timeIntervalSince(now))
            remainingSeconds = Int(ceil(rem))
            progressRatio = min(max((total - rem) / total, 0.0), 1.0)
        } else {
            if stats.lastCountedCycleId != snap.cycleId {
                stats.completedCycles += 1
                stats.lastCountedCycleId = snap.cycleId
            }
            activeSnapshot = nil
            ActiveCycleSnapshot.save(nil)
            phase = .idle
            remainingSeconds = Int((settings.workMinutes * 60.0).rounded())
            progressRatio = 0
            microBlinkFired = false
        }
    }
}
