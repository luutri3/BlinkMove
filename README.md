# BlinkMove — Bảo vệ mắt 20-20-20, Vận động phòng trĩ & Pomodoro văn phòng

Phần mềm nhẹ, yên tĩnh, thiết kế theo cơ chế **chủ động bấm từng chu kỳ (`One-Shot Cycle`)** — kết thúc giờ nghỉ sẽ tự về trạng thái `Sẵn sàng`, không bao giờ kêu oan lúc nghỉ trưa hay họp hành.

---

## 1. Sử dụng trên máy tính Windows (10 & 11)

File chạy sẵn nằm tại:
`dist\win-x64\BlinkMove.exe` *(bản chạy trên máy đã có .NET 8 Runtime)*

Nếu muốn mang sang máy công ty khác chưa cài `.NET 8`, chạy script:
`windows\publish-portable-standalone.ps1` để xuất bản độc lập tại `dist\win-x64-standalone\BlinkMove.exe`.

### Tính năng nổi bật trên Windows
- **Giao diện Sáng / Tối (Theo hệ thống):** tự động nhận chế độ Sáng hoặc Tối của Windows, iOS và Android; hỗ trợ chọn thủ công trong Cài đặt.
- **Hiện 2 lớp trên Taskbar:**
  - **System Tray động** (khay hệ thống): vẽ trực tiếp số phút còn lại và đổi màu theo trạng thái (`Xanh lá` làm việc, `Vàng` ≤ 2 phút, `Xanh dương` đang nghỉ).
  - **Taskbar Mini-Pill**: thanh nhỏ nổi sát mép Taskbar (tự phóng mượt theo DPI 100%–200%), kéo thả đặt đâu cũng được, click để mở/ẩn cửa sổ chính, click đúp để bắt đầu/tạm dừng.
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

## 2. Cài đặt trên điện thoại Android (`.apk`) — Chạy offline khi tắt màn hình

File cài đặt đã build và ký sẵn tại:
- `dist\android\BlinkMove.apk`
- Hoặc bản chép sẵn trong bộ Portable: `Bo_Phan_Mem_Portable_Win10_11\12_BlinkMove_NghiMatVanDong\BlinkMove_Android.apk`

### Cách cài & thiết lập để chạy chính xác lúc tắt màn hình
1. Chép file `.apk` sang điện thoại Android (hoặc cài qua `adb install -r BlinkMove.apk`), bấm mở file và bật **Cho phép cài ứng dụng từ nguồn này**.
2. Mở app **BlinkMove** → vào tab **Cài đặt** → kiểm tra mục **"Chạy chính xác khi tắt màn hình"**:
   - Bấm **Cấp quyền** cho **Quyền Thông báo** (Android 13+).
   - Bấm **Mở cài đặt** cho **Báo thức chính xác** (Android 12+) và **Không tối ưu hóa pin** (rất quan trọng với Xiaomi/Samsung/Oppo/Vivo).
3. Bấm **"Thử báo thức tắt màn hình (sau 5 giây)"**, khóa ngay màn hình điện thoại để kiểm chứng máy tự rung/báo đúng giờ.
4. Khi bấm **Bắt đầu chu kỳ mới**, đồng hồ đếm ngược sẽ hiện trực tiếp trên **Màn hình khóa** và tự tắt chu kỳ về `Sẵn sàng` sau khi hết giờ nghỉ.

---

## 3. Build & Cài app iPhone (`.ipa`) miễn phí bằng GitHub + GBox

App iOS viết bằng **SwiftUI thuần**, **không dùng Push Notification**, **không chứa Entitlement phức tạp** nên ký và cài qua chứng chỉ **GBox** hoàn toàn ổn định, chạy chuẩn **khi tắt màn hình iPhone**.

1. Mở trình duyệt **Chrome hoặc Edge** trên máy tính, đăng nhập tài khoản **GitHub Free** (lưu ý: không cần đăng nhập trong trình duyệt của Antigravity).
2. Tạo một Repository mới trên GitHub (ví dụ tên `BlinkMove`, có thể chọn Public hoặc Private).
3. Tải toàn bộ thư mục `d:\PhanMemTuViet\BlinkMove` lên repository đó (đảm bảo trên GitHub có cả thư mục `.github/workflows/build-ios.yml` và `ios/`).
4. Vào tab **Actions** trên GitHub → chọn **Build iOS Unsigned IPA (BlinkMove)** → bấm **Run workflow** (hoặc nó tự chạy ngay khi push thư mục `ios/`).
5. Đợi ~2 phút, tải Artifact **`BlinkMove-Unsigned-IPA`** → giải nén lấy `BlinkMove-Unsigned.ipa`.
6. Chuyển file `.ipa` vào iPhone, mở **GBox** → ký bằng chứng chỉ của bạn → cài đặt.

---

## 4. Cấu hình báo "Hết giờ nghỉ" rung trên Xiaomi Mi Band 10 (iOS)

### Cách A: Chạy chu kỳ trực tiếp trên app iPhone `BlinkMove`
1. Trên iPhone: *Cài đặt → Thông báo → BlinkMove* → bật **Cho phép Thông báo**, bật **Màn hình khóa** và **Trung tâm thông báo**.
2. Trong app **Mi Fitness** (iOS): *Thiết bị → Thông báo ứng dụng* → kéo bật mục **"Khác" (Other)**.
3. Trong tab *Cài đặt* của `BlinkMove`: chọn âm thanh **"Im lặng (Chỉ rung Mi Band)"** (hoặc gạt cần im lặng trên iPhone) → bấm **"Gửi thông báo thử"** rồi khóa màn hình 3 giây để kiểm tra cổ tay rung.
4. Khi bấm Bắt đầu chu kỳ và tắt màn hình iPhone, hết giờ làm việc Mi Band 10 rung nhắc đứng dậy; hết 3 phút nghỉ Mi Band 10 tiếp tục rung báo quay lại làm việc.

### Cách B: Chạy trên PC Windows và đẩy rung sang Mi Band 10 qua `Bark` (Khuyên dùng) hoặc `Telegram Bot`
1. **Cách 1 — Bark (APNs trực tiếp, khuyên dùng trên iOS):**
   - Cài app **`Bark`** miễn phí từ App Store trên iPhone → copy mã Key hoặc đường link trong app.
   - Trên PC: mở `BlinkMove → Cài đặt → Tab Mi Band 10` → chọn **`Bark (Khuyên dùng iOS - APNs trực tiếp)`** → dán Key hoặc Link vào ô **Key / Link Bark** → bấm **Lưu cài đặt**.
   - Trên iPhone: *Cài đặt → Thông báo → Bark* → **TẮT mục Âm thanh**, giữ bật **Màn hình khóa** và **Trung tâm thông báo**; đảm bảo **Mi Fitness** đã bật mục **"Khác" (Other)**.
2. **Cách 2 — Telegram Bot (có nút Tự lấy ID 1 chạm):**
   - Tạo Bot từ `@BotFather`, dán **Bot Token** vào tab **Mi Band 10**, bấm **Start** (hoặc gửi `'hi'`) với Bot trên Telegram rồi bấm nút **`Tự lấy ID`** trên BlinkMove.
   - Bật công tắc **Telegram** trong **Mi Fitness**, và trong khung chat Bot tắt âm thanh về **Không (None)**.
3. **Kiểm tra:** Khóa tắt màn hình iPhone rồi bấm **"Gửi thử sang Mi Band"** trên PC — điện thoại im re 100%, chỉ có Mi Band 10 trên cổ tay bạn rung nhẹ!
