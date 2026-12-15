import SwiftUI

struct EyeDropsStatsView: View {
    @EnvironmentObject private var viewModel: BlinkMoveViewModel
    @State private var selectedTime = Calendar.current.date(bySettingHour: 14, minute: 0, second: 0, of: Date()) ?? Date()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Thống kê hôm nay")) {
                    HStack {
                        Text("Chu kỳ hoàn thành")
                        Spacer()
                        Text("\(viewModel.stats.completedCycles)")
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                    }
                    HStack {
                        Text("Chớp mắt giữa chu kỳ")
                        Spacer()
                        Text("\(viewModel.stats.completedMicroBlinks)")
                            .fontWeight(.bold)
                    }
                    HStack {
                        Text("Số cốc nước")
                        Spacer()
                        Text("\(viewModel.stats.waterCups) / \(viewModel.stats.waterGoal)")
                            .fontWeight(.bold)
                            .foregroundColor(.cyan)
                        Button("+1") {
                            viewModel.addWaterCup()
                        }
                        .buttonStyle(.bordered)
                    }
                    HStack {
                        Text("Số lần nhỏ mắt")
                        Spacer()
                        Text("\(viewModel.stats.eyeDropsCount)")
                            .fontWeight(.bold)
                            .foregroundColor(.orange)
                        Button("+1") {
                            viewModel.addEyeDropCount()
                        }
                        .buttonStyle(.bordered)
                    }
                }

                Section(header: Text("Lịch nhắc nhỏ mắt cố định")) {
                    Toggle("Bật nhắc nhỏ mắt hàng ngày", isOn: $viewModel.settings.enableEyeDropReminders)
                        .onChange(of: viewModel.settings.enableEyeDropReminders) { _ in
                            viewModel.refreshEyeDropSchedule()
                        }

                    HStack {
                        Text("Thuốc nhỏ mắt")
                        Spacer()
                        TextField("Novotane Ultra", text: $viewModel.settings.eyeDropNote)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.secondary)
                    }
                    .onChange(of: viewModel.settings.eyeDropNote) { _ in
                        viewModel.refreshEyeDropSchedule()
                    }
                }

                Section(header: Text("Khung giờ nhắc (kéo trái để xóa)")) {
                    ForEach(viewModel.settings.eyeDropTimes, id: \.self) { timeStr in
                        HStack {
                            Image(systemName: "drop.fill")
                                .foregroundColor(.cyan)
                            Text(timeStr)
                                .font(.body.monospacedDigit())
                        }
                    }
                    .onDelete { offsets in
                        viewModel.removeEyeDropTimes(at: offsets)
                    }

                    HStack {
                        DatePicker("Chọn giờ", selection: $selectedTime, displayedComponents: .hourAndMinute)
                        Button("Thêm") {
                            let f = DateFormatter()
                            f.calendar = Calendar(identifier: .gregorian)
                            f.locale = Locale(identifier: "en_US_POSIX")
                            f.dateFormat = "HH:mm"
                            viewModel.addEyeDropTime(f.string(from: selectedTime))
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Nhỏ mắt & Thống kê")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }
}
