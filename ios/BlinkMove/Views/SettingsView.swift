import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject private var viewModel: BlinkMoveViewModel
    @ObservedObject private var notifManager = NotificationManager.shared
    @State private var testSentNotice = false

    private var permissionLabel: String {
        switch notifManager.authorizationStatus {
        case .authorized: return "Đã cấp quyền"
        case .denied: return "Đang bị từ chối (mở Cài đặt iOS để bật)"
        case .provisional: return "Tạm thời"
        case .ephemeral: return "Tạm thời"
        case .notDetermined: return "Chưa hỏi quyền"
        @unknown default: return "Không rõ"
        }
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Thời lượng chu kỳ")) {
                    Stepper(value: $viewModel.settings.workMinutes, in: 1...180, step: 1) {
                        HStack {
                            Text("Làm việc")
                            Spacer()
                            Text("\(Int(viewModel.settings.workMinutes)) phút")
                                .foregroundColor(.secondary)
                        }
                    }

                    Stepper(value: $viewModel.settings.breakMinutes, in: 0.5...60, step: 0.5) {
                        HStack {
                            Text("Nghỉ ngơi")
                            Spacer()
                            Text(viewModel.settings.breakMinutes < 1
                                 ? "\(Int((viewModel.settings.breakMinutes * 60).rounded())) giây"
                                 : String(format: "%.1f phút", viewModel.settings.breakMinutes))
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Section(header: Text("Chế độ mắt khô (chớp mắt giữa chu kỳ)")) {
                    Toggle("Nhắc chớp mắt 5 giây tại chỗ", isOn: $viewModel.settings.enableMidCycleMicroBlink)

                    if viewModel.settings.enableMidCycleMicroBlink {
                        Stepper(value: $viewModel.settings.midCycleMicroBlinkMinute, in: 1...120, step: 1) {
                            HStack {
                                Text("Nhắc ở phút thứ")
                                Spacer()
                                Text("\(Int(viewModel.settings.midCycleMicroBlinkMinute))")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }

                Section(header: Text("Giao diện")) {
                    Picker("Chế độ giao diện", selection: $viewModel.settings.themeMode) {
                        ForEach(AppThemeMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                }

                Section(header: Text("Âm thanh & Thông báo khóa màn hình")) {
                    Picker("Âm thanh thông báo", selection: $viewModel.settings.soundMode) {
                        ForEach(NotificationSoundMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    .onChange(of: viewModel.settings.soundMode) { _ in
                        viewModel.refreshEyeDropSchedule()
                    }

                    HStack {
                        Text("Trạng thái quyền")
                        Spacer()
                        Text(permissionLabel)
                            .font(.caption)
                            .foregroundColor(notifManager.authorizationStatus == .authorized ? .green : .orange)
                    }

                    Button("Cấp quyền & Gửi thông báo thử (sau 3 giây)") {
                        Task {
                            let granted = await notifManager.requestPermissionIfNeeded()
                            if granted {
                                notifManager.sendTestNotification(settings: viewModel.settings)
                                testSentNotice = true
                            }
                        }
                    }

                    if testSentNotice {
                        Text("Đã hẹn sau 3 giây! Hãy thử khóa màn hình iPhone ngay để kiểm tra thông báo và độ rung trên Mi Band 10.")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }

                Section(header: Text("Hướng dẫn nối Xiaomi Mi Band 10")) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("1. Vào Cài đặt iPhone → Thông báo → BlinkMove: bật Màn hình khóa & Trung tâm thông báo.")
                        Text("2. Mở app Mi Fitness → Thiết bị → Thông báo ứng dụng → bật mục \"Khác\" (Other).")
                        Text("3. Chọn âm thanh \"Im lặng\" ở trên (hoặc gạt cần im lặng trên iPhone) để ở văn phòng chỉ rung cổ tay, không kêu loa.")
                        Text("4. Nhấn giữ thông báo nghỉ trên màn hình khóa iPhone sẽ có sẵn nút Hoãn 5 phút / Dừng chu kỳ.")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Cài đặt")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }
}
