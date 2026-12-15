# BlinkMove — Bảo vệ mắt 20-20-20, Vận động phòng trĩ & Pomodoro văn phòng

Phần mềm nhẹ, yên tĩnh, thiết kế theo cơ chế **chủ động bấm từng chu kỳ (`One-Shot Cycle`)** — kết thúc giờ nghỉ sẽ tự về trạng thái `Sẵn sàng`, không bao giờ kêu oan lúc nghỉ trưa hay họp hành.

---

## 1. Sử dụng trên máy tính Windows (10 & 11)

File chạy sẵn nằm tại:
`dist\win-x64\BlinkMove.exe` *(bản chạy trên máy đã có .NET 8 Runtime)*

Nếu muốn mang sang máy công ty khác chưa cài `.NET 8`, chạy script:
`windows\publish-portable-standalone.ps1` để xuất bản độc lập tại `dist\win-x64-standalone\BlinkMove.exe`.

### Tính năng nổi bật trên Windows
- **Hiện 2 lớp trên Taskbar:**
  - **System Tray động** (khay hệ thống): vẽ trực tiếp số phút còn lại và đổi màu theo trạng thái (`Xanh lá` làm việc, `Vàng` ≤ 2 phút, `Xanh dương` đang nghỉ).
  - **Taskbar Mini-Pill**: thanh nhỏ nổi sát mép Taskbar (`156×34 px`), kéo thả đặt đâu cũng được, click để mở/ẩn cửa sổ chính, click đúp để bắt đầu/tạm dừng.
- **4 Preset khoa học (chọn 1 chạm):**
  - `Cân bằng (Mặc định)`: **25 phút làm / 3 phút nghỉ** — đủ cho nhìn xa >6 m + đứng dậy đi lại phòng trĩ + uống ngụm nước.
  - `Văn phòng`: **30 phút / 3 phút**.
  - `Chuyên mắt`: **20 phút / 30 giây** (20-20-20).
  - `Pomodoro sâu`: **25 phút / 5 phút**.
- **Chế độ mắt khô (phút thứ 15):** hiện thanh nhắc siêu nhẹ `5 giây` ở góc màn hình để bạn chớp mắt chậm khép kín mi ngay tại chỗ, **không chiếm bàn phím**, không ngắt mạch gõ chữ.
- **Chế độ Văn phòng Yên tĩnh (`Silent PC Mode`):** bật sẵn mặc định — **tắt hoàn toàn âm thanh loa máy tính**.
- **Smart Idle & Toàn màn hình:** tự hủy chu kỳ nếu bạn rời máy quá 4 phút hoặc khóa máy (`Win + L`); tự hoãn popup nếu đang họp/trình chiếu toàn màn hình.
- **Lịch nhắc nhỏ mắt cố định:** mặc định `07:00`, `11:30`, `16:30`, `21:00` (*Novotane Ultra*, tùy chỉnh tự do).

---

## 2. Build & Cài app iPhone (`.ipa`) miễn phí bằng GitHub + GBox

App iOS viết bằng **SwiftUI thuần**, **không dùng Push Notification**, **không chứa Entitlement phức tạp** nên ký và cài qua chứng chỉ **GBox** hoàn toàn ổn định, chạy chuẩn **khi tắt màn hình iPhone**.

1. Mở trình duyệt **Chrome hoặc Edge** trên máy tính, đăng nhập tài khoản **GitHub Free** (lưu ý: không cần đăng nhập trong trình duyệt của Antigravity).
2. Tạo một Repository mới trên GitHub (ví dụ tên `BlinkMove`, có thể chọn Public hoặc Private).
3. Tải toàn bộ thư mục `d:\PhanMemTuViet\BlinkMove` lên repository đó (đảm bảo trên GitHub có cả thư mục `.github/workflows/build-ios.yml` và `ios/`).
4. Vào tab **Actions** trên GitHub → chọn **Build iOS Unsigned IPA (BlinkMove)** → bấm **Run workflow** (hoặc nó tự chạy ngay khi push thư mục `ios/`).
5. Đợi ~2 phút, tải Artifact **`BlinkMove-Unsigned-IPA`** → giải nén lấy `BlinkMove-Unsigned.ipa`.
6. Chuyển file `.ipa` vào iPhone, mở **GBox** → ký bằng chứng chỉ của bạn → cài đặt.

---

## 3. Cấu hình báo "Hết giờ nghỉ" rung trên Xiaomi Mi Band 10 (iOS)

### Cách A: Chạy chu kỳ trực tiếp trên app iPhone `BlinkMove`
1. Trên iPhone: *Cài đặt → Thông báo → BlinkMove* → bật **Cho phép Thông báo**, bật **Màn hình khóa** và **Trung tâm thông báo**.
2. Trong app **Mi Fitness** (iOS): *Thiết bị → Thông báo ứng dụng* → kéo bật mục **"Khác" (Other)**.
3. Trong tab *Cài đặt* của `BlinkMove`: chọn âm thanh **"Im lặng (Chỉ rung Mi Band)"** (hoặc gạt cần im lặng trên iPhone) → bấm **"Gửi thông báo thử"** rồi khóa màn hình 3 giây để kiểm tra cổ tay rung.
4. Khi bấm Bắt đầu chu kỳ và tắt màn hình iPhone, hết giờ làm việc Mi Band 10 rung nhắc đứng dậy; hết 3 phút nghỉ Mi Band 10 tiếp tục rung báo quay lại làm việc.

### Cách B: Chạy trên PC Windows và đẩy rung sang Mi Band 10 qua `ntfy` (Khuyên dùng) hoặc `Telegram Bot`
1. Cài app **`ntfy`** miễn phí từ App Store trên iPhone.
2. Trên PC: mở `BlinkMove → Cài đặt → Tab Mi Band 10` → chọn **`ntfy (Khuyên dùng - Im lặng)`** → bấm **"Tạo mã"** để tạo tên Topic bí mật ngẫu nhiên (ví dụ `blinkmove-k8m3p9x2q4`).
3. Trên app `ntfy` iPhone: bấm dấu `+` đăng ký đúng tên Topic đó.
4. Trên iPhone: *Cài đặt → Thông báo → ntfy* → **TẮT mục Âm thanh**, giữ bật **Màn hình khóa** và **Trung tâm thông báo**; đảm bảo **Mi Fitness** đã bật mục **"Khác" (Other)**.
5. Bấm **"Gửi thử sang Mi Band"** trên PC — điện thoại im re 100%, chỉ có Mi Band 10 trên cổ tay bạn rung nhẹ!
*(Ngoài ra có thể chọn `Telegram Bot` ngay trong cùng tab Cài đặt nếu muốn).*
