import SwiftUI

struct TimerView: View {
    @EnvironmentObject private var viewModel: BlinkMoveViewModel
    @Environment(\.colorScheme) private var colorScheme

    private let gridColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    private var isLight: Bool { colorScheme == .light }

    private var accentColor: Color {
        switch viewModel.phase {
        case .idle:
            return isLight
                ? Color(red: 0.02, green: 0.59, blue: 0.41)
                : Color(red: 0.06, green: 0.73, blue: 0.51)
        case .working:
            if viewModel.remainingSeconds <= 120 {
                return isLight
                    ? Color(red: 0.85, green: 0.47, blue: 0.02)
                    : Color(red: 0.96, green: 0.62, blue: 0.04)
            }
            return isLight
                ? Color(red: 0.02, green: 0.59, blue: 0.41)
                : Color(red: 0.06, green: 0.73, blue: 0.51)
        case .onBreak:
            return isLight
                ? Color(red: 0.01, green: 0.52, blue: 0.78)
                : Color(red: 0.05, green: 0.65, blue: 0.91)
        }
    }

    private var accentButtonTextColor: Color {
        isLight ? .white : .black
    }

    private var phaseTitle: String {
        switch viewModel.phase {
        case .idle: return "SẴN SÀNG"
        case .working: return "ĐANG LÀM VIỆC"
        case .onBreak: return "ĐANG NGHỈ NGƠI"
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 18) {
                    // Vòng tròn đồng hồ
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.25), lineWidth: 14)

                        Circle()
                            .trim(from: 0, to: CGFloat(viewModel.progressRatio))
                            .stroke(accentColor, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 0.4), value: viewModel.progressRatio)

                        VStack(spacing: 6) {
                            Text(phaseTitle)
                                .font(.caption.weight(.bold))
                                .foregroundColor(accentColor)

                            Text(viewModel.formattedClock())
                                .font(.system(size: 46, weight: .bold, design: .rounded))
                                .monospacedDigit()
                                .foregroundColor(.primary)

                            if viewModel.phase == .working && viewModel.settings.enableMidCycleMicroBlink && viewModel.settings.workMinutes > viewModel.settings.midCycleMicroBlinkMinute {
                                Text(viewModel.microBlinkFired
                                     ? "Đã nhắc chớp mắt phút \(Int(viewModel.settings.midCycleMicroBlinkMinute))"
                                     : "Chớp mắt phút \(Int(viewModel.settings.midCycleMicroBlinkMinute))")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            } else {
                                Text(viewModel.phase == .idle
                                     ? "Tự bấm mỗi chu kỳ • Không tự lặp"
                                     : "Có thể tắt màn hình ngay bây giờ")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .frame(width: 220, height: 220)
                    .padding(.top, 8)

                    // Checklist 3 trong 1 khi đang nghỉ
                    if viewModel.phase == .onBreak {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("LÀM NGAY TRONG LÚC NGHỈ")
                                .font(.caption.weight(.bold))
                                .foregroundColor(accentColor)
                            Text("1. Nhìn xa >6 m & chớp mắt chậm 20 giây")
                            Text("2. Đứng dậy đi lại, xoay vai/duỗi lưng (phòng trĩ)")
                            Text("3. Uống 1 ngụm nước — KHÔNG cầm điện thoại!")
                        }
                        .font(.subheadline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(14)
                    }

                    // Nút điều khiển chính
                    HStack(spacing: 12) {
                        switch viewModel.phase {
                        case .idle:
                            Button(action: { viewModel.startCycle() }) {
                                Label("Bắt đầu chu kỳ mới", systemImage: "play.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(accentColor)
                                    .foregroundColor(accentButtonTextColor)
                                    .cornerRadius(14)
                            }

                        case .working:
                            Button(action: { viewModel.cancelCycle() }) {
                                Label("Dừng chu kỳ", systemImage: "stop.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Color(.secondarySystemBackground))
                                    .foregroundColor(.primary)
                                    .cornerRadius(14)
                            }

                        case .onBreak:
                            Button(action: { viewModel.snoozeBreak(minutes: 5) }) {
                                Label("Hoãn 5 phút", systemImage: "clock.arrow.circlepath")
                                    .font(.subheadline.weight(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(isLight
                                                ? Color(red: 0.85, green: 0.47, blue: 0.02)
                                                : Color(red: 0.96, green: 0.62, blue: 0.04))
                                    .foregroundColor(accentButtonTextColor)
                                    .cornerRadius(14)
                            }

                            Button(action: { viewModel.finishBreakEarly() }) {
                                Label("Xong nghỉ", systemImage: "checkmark.circle.fill")
                                    .font(.subheadline.weight(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(accentColor)
                                    .foregroundColor(accentButtonTextColor)
                                    .cornerRadius(14)
                            }
                        }
                    }

                    // 4 Preset
                    VStack(alignment: .leading, spacing: 8) {
                        Text("NHỊP CHU KỲ KHOA HỌC")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.secondary)

                        LazyVGrid(columns: gridColumns, spacing: 10) {
                            ForEach(CyclePresetItem.all) { preset in
                                let isSelected = viewModel.settings.selectedPresetId == preset.id
                                Button(action: { viewModel.applyPreset(preset) }) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(preset.name)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(.primary)
                                        Text(preset.subtitle)
                                            .font(.caption)
                                            .foregroundColor(isSelected ? accentColor : .secondary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(isSelected ? accentColor.opacity(0.18) : Color(.secondarySystemBackground))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(isSelected ? accentColor : Color.clear, lineWidth: 1.5)
                                    )
                                    .cornerRadius(12)
                                }
                            }
                        }
                    }

                    // Công tắc mắt khô phút 15
                    Toggle(isOn: $viewModel.settings.enableMidCycleMicroBlink) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Nhắc chớp mắt phút \(Int(viewModel.settings.midCycleMicroBlinkMinute))")
                                .font(.subheadline.weight(.medium))
                            Text("Nhắc nhẹ 5 giây tại chỗ khi mắt khô nhiều")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(14)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)

                    // Tóm tắt nhanh hôm nay
                    HStack(spacing: 12) {
                        StatBadge(title: "Chu kỳ", value: "\(viewModel.stats.completedCycles)", color: accentColor)

                        Button(action: { viewModel.addWaterCup() }) {
                            StatBadge(
                                title: "Nước (+1)",
                                value: "\(viewModel.stats.waterCups)/\(viewModel.stats.waterGoal)",
                                color: Color(red: 0.05, green: 0.65, blue: 0.91)
                            )
                        }

                        Button(action: { viewModel.addEyeDropCount() }) {
                            StatBadge(
                                title: "Nhỏ mắt (+1)",
                                value: "\(viewModel.stats.eyeDropsCount)",
                                color: Color(red: 0.96, green: 0.62, blue: 0.04)
                            )
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("BlinkMove")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }
}

private struct StatBadge: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline.weight(.bold))
                .foregroundColor(color)
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}
