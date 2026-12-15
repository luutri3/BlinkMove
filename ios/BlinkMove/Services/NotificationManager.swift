import Foundation
import UserNotifications

extension Notification.Name {
    static let blinkMoveStateDidUpdate = Notification.Name("BlinkMoveStateDidUpdate")
}

@MainActor
final class NotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private let cycleNotificationIds = [
        "bm_micro_blink",
        "bm_work_end",
        "bm_break_end"
    ]

    private let catBreakStart = "BLINKMOVE_BREAK_START"
    private let catEyeDrop = "BLINKMOVE_EYE_DROP"
    private let actionSnooze5 = "ACTION_SNOOZE_5"
    private let actionCancelCycle = "ACTION_CANCEL_CYCLE"
    private let actionEyeDropDone = "ACTION_EYE_DROP_DONE"

    private override init() {
        super.init()
    }

    func configure() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        registerCategories(center: center)
        refreshAuthorizationStatus()
    }

    func refreshAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            let status = settings.authorizationStatus
            Task { @MainActor in
                self?.authorizationStatus = status
            }
        }
    }

    func requestPermissionIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            refreshAuthorizationStatus()
            return granted
        } catch {
            refreshAuthorizationStatus()
            return false
        }
    }

    func scheduleOneShotCycle(snapshot: ActiveCycleSnapshot, settings: AppSettings) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: cycleNotificationIds)

        let now = Date()
        let sound = resolveSound(settings.soundMode)

        // 1. Nhắc chớp mắt siêu nhẹ phút 15 (tùy chọn)
        if let microDate = snapshot.microBlinkDate {
            let interval = microDate.timeIntervalSince(now)
            if interval > 1.0 {
                let content = UNMutableNotificationContent()
                content.title = "Chớp mắt chậm 5 giây"
                content.body = "Chớp mắt chậm 5 lần khép kín mi ngay tại chỗ nhé!"
                content.sound = sound

                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
                let req = UNNotificationRequest(identifier: "bm_micro_blink", content: content, trigger: trigger)
                center.add(req)
            }
        }

        // 2. Bắt đầu nghỉ (hết thời gian làm việc)
        let workInterval = snapshot.workEndDate.timeIntervalSince(now)
        if workInterval > 1.0 {
            let breakText = settings.breakMinutes < 1
                ? "\(Int((settings.breakMinutes * 60).rounded())) giây"
                : "\(formatMinutes(settings.breakMinutes)) phút"

            let content = UNMutableNotificationContent()
            content.title = "Nghỉ mắt & đứng dậy (\(breakText))"
            content.body = "Nhìn xa >6 m, chớp mắt chậm 20s, đi lại & uống nước. Không cầm điện thoại!"
            content.sound = sound
            content.categoryIdentifier = catBreakStart

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: workInterval, repeats: false)
            let req = UNNotificationRequest(identifier: "bm_work_end", content: content, trigger: trigger)
            center.add(req)
        }

        // 3. Hết giờ nghỉ (tự dừng One-Shot về Sẵn sàng)
        let breakInterval = snapshot.breakEndDate.timeIntervalSince(now)
        if breakInterval > 1.0 {
            let content = UNMutableNotificationContent()
            content.title = "Hết giờ nghỉ rồi!"
            content.body = "Quay lại làm việc nhé. Mở BlinkMove bấm Bắt đầu khi sẵn sàng chu kỳ mới."
            content.sound = sound

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: breakInterval, repeats: false)
            let req = UNNotificationRequest(identifier: "bm_break_end", content: content, trigger: trigger)
            center.add(req)
        }
    }

    func cancelCycleNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: cycleNotificationIds)
        center.removeDeliveredNotifications(withIdentifiers: cycleNotificationIds)
    }

    func rescheduleDailyEyeDrops(settings: AppSettings) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { [weak self] requests in
            guard let self else { return }
            let oldIds = requests.map(\.identifier).filter { $0.hasPrefix("bm_eyedrop_") }
            if !oldIds.isEmpty {
                center.removePendingNotificationRequests(withIdentifiers: oldIds)
            }

            guard settings.enableEyeDropReminders else { return }
            let sound = Self.makeSound(settings.soundMode)

            for timeStr in settings.eyeDropTimes {
                let parts = timeStr.split(separator: ":")
                guard parts.count == 2,
                      let hour = Int(parts[0]),
                      let minute = Int(parts[1]) else {
                    continue
                }

                var comps = DateComponents()
                comps.hour = hour
                comps.minute = minute

                let content = UNMutableNotificationContent()
                content.title = "Đến giờ nhỏ mắt (\(timeStr))"
                content.body = "Nhỏ 1 giọt \(settings.eyeDropNote) mỗi bên mắt và nhắm nhẹ 30 giây."
                content.sound = sound
                content.categoryIdentifier = self.catEyeDrop

                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
                let id = "bm_eyedrop_\(String(format: "%02d%02d", hour, minute))"
                center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            }
        }
    }

    func sendTestNotification(settings: AppSettings) {
        let content = UNMutableNotificationContent()
        content.title = "BlinkMove • Thử thông báo"
        content.body = "Nếu Mi Band 10 rung và hiện chữ này, bạn đã cài đặt thành công!"
        content.sound = resolveSound(settings.soundMode)

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3.0, repeats: false)
        let req = UNNotificationRequest(identifier: "bm_test_ping", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    private func registerCategories(center: UNUserNotificationCenter) {
        let snooze = UNNotificationAction(
            identifier: actionSnooze5,
            title: "Hoãn 5 phút",
            options: []
        )
        let cancel = UNNotificationAction(
            identifier: actionCancelCycle,
            title: "Dừng chu kỳ",
            options: [.destructive]
        )
        let breakCategory = UNNotificationCategory(
            identifier: catBreakStart,
            actions: [snooze, cancel],
            intentIdentifiers: [],
            options: []
        )

        let eyeDone = UNNotificationAction(
            identifier: actionEyeDropDone,
            title: "Đã nhỏ mắt (+1)",
            options: []
        )
        let eyeCategory = UNNotificationCategory(
            identifier: catEyeDrop,
            actions: [eyeDone],
            intentIdentifiers: [],
            options: []
        )

        center.setNotificationCategories([breakCategory, eyeCategory])
    }

    private func resolveSound(_ mode: NotificationSoundMode) -> UNNotificationSound? {
        Self.makeSound(mode)
    }

    private nonisolated static func makeSound(_ mode: NotificationSoundMode) -> UNNotificationSound? {
        switch mode {
        case .gentleChime:
            return UNNotificationSound(named: UNNotificationSoundName("gentle_chime.wav"))
        case .systemDefault:
            return .default
        case .silent:
            return nil
        }
    }

    private func formatMinutes(_ val: Double) -> String {
        val.truncatingRemainder(dividingBy: 1) == 0 ? "\(Int(val))" : String(format: "%.1f", val)
    }

    private func handleNotificationAction(actionIdentifier: String, requestIdentifier: String) {
        switch actionIdentifier {
        case actionSnooze5:
            let settings = AppSettings.load()
            let now = Date()
            let workEnd = now.addingTimeInterval(5 * 60)
            let breakEnd = workEnd.addingTimeInterval(max(10, settings.breakMinutes * 60))
            let snapshot = ActiveCycleSnapshot(
                cycleId: UUID().uuidString,
                workStartDate: now,
                workEndDate: workEnd,
                breakEndDate: breakEnd,
                microBlinkDate: nil,
                microBlinkCounted: true
            )
            ActiveCycleSnapshot.save(snapshot)
            scheduleOneShotCycle(snapshot: snapshot, settings: settings)
            NotificationCenter.default.post(name: .blinkMoveStateDidUpdate, object: nil)

        case actionCancelCycle:
            ActiveCycleSnapshot.save(nil)
            cancelCycleNotifications()
            NotificationCenter.default.post(name: .blinkMoveStateDidUpdate, object: nil)

        case actionEyeDropDone:
            var stats = DailyStats.load()
            stats.ensureToday()
            stats.eyeDropsCount += 1
            stats.save()
            NotificationCenter.default.post(name: .blinkMoveStateDidUpdate, object: nil)

        default:
            break
        }
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [.banner, .list, .sound]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let actionId = response.actionIdentifier
        let requestId = response.notification.request.identifier
        await MainActor.run {
            self.handleNotificationAction(actionIdentifier: actionId, requestIdentifier: requestId)
        }
    }
}
