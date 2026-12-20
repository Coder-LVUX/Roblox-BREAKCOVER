# BREAKCOVER — UI Design System & Quy Chuẩn Đồ Họa Giao Diện

Tài liệu này quy định bảng màu, bố cục, font chữ và phong cách hình ảnh thống nhất cho toàn bộ giao diện (Screens & HUD) của dự án **BREAKCOVER**, giúp các thành viên trong nhóm thiết kế và lập trình đồng bộ 100%.

---

## 1. Triết Lý Thiết Kế (Grounded Military Tactical)

* **Chân thật & Thực dụng:** Không sử dụng hiệu ứng khoa học viễn tưởng (hologram phát sáng, viền neon rực, nền tím/xanh dương phát quang).
* **Ưu tiên không gian 3D:** Các màn hình ngoài trận (`Home`, `Loadout`) phải để nền chính trong suốt (`BackgroundTransparency = 1`) hoặc tối mờ nhẹ để camera Roblox chiếu thẳng vào nhân vật, bàn sửa súng hoặc đấu trường thật.
* **Độ tương phản rõ ràng:** Dùng tông xám chì quân sự làm nền, viền thép mỏng để tách khối, và màu cam đất làm điểm nhấn hành động chính.

---

## 2. Bảng Màu Chuẩn (Color Palette)

Mọi UI trong `src/client/UI/` sử dụng bộ màu cố định sau:

| Vai trò | Tên màu | Giá trị RGB (Luau) | Mã Hex | Mục đích sử dụng |
| :--- | :--- | :--- | :--- | :--- |
| **Nền Panel chính** | Charcoal Slate | `Color3.fromRGB(22, 25, 30)` | `#16191E` | Khung sidebar, panel lớn (`BackgroundTransparency = 0.08` khi đè lên 3D) |
| **Nền Thẻ / Nút phụ** | Gunmetal Gray | `Color3.fromRGB(32, 36, 43)` | `#20242B` | Nút bấm phụ, thẻ người chơi, ô cài đặt, danh sách item |
| **Nền Thanh Bar** | Deep Iron | `Color3.fromRGB(40, 45, 54)` | `#282D36` | Phần nền rỗng của thanh chỉ số (Stat bar / HP bar) |
| **Viền Khối** | Steel Border | `Color3.fromRGB(64, 70, 80)` | `#404650` | `UIStroke` tách khối giữa các panel và thẻ |
| **Điểm nhấn chính** | Tactical Amber | `Color3.fromRGB(180, 95, 24)` | `#B45F18` | Nút hành động chính (`CHƠI NGAY`), tab đang chọn, mục đang trang bị |
| **Thanh tiến trình** | Amber Fill | `Color3.fromRGB(217, 119, 6)` | `#D97706` | Thanh chỉ số vũ khí, giá trị thông số nổi bật |
| **Xác nhận / Sẵn sàng** | Tactical Green | `Color3.fromRGB(22, 163, 74)` | `#16A34A` | Nút `SẴN SÀNG`, trạng thái bật (`BẬT`) |
| **Hủy / Cảnh báo** | Tactical Red | `Color3.fromRGB(185, 28, 28)` | `#B91C1C` | Nút `HỦY SẴN SÀNG`, cảnh báo sát thương |
| **Chữ chính** | Off-White | `Color3.fromRGB(238, 240, 244)` | `#EEF0F4` | Tiêu đề, tên vũ khí, tên người chơi |
| **Chữ phụ / Mô tả** | Muted Steel | `Color3.fromRGB(154, 162, 174)` | `#9AA2AE` | Phụ đề, mô tả vũ khí, nhãn thông số |

---

## 3. Thông Số Hình Khối & Typography

### Hình khối (Geometry)
* **Bo góc (`UICorner`):**
  * Panel lớn / Sidebar: `8px` (`UDim.new(0, 8)`)
  * Nút bấm / Thẻ / Row: `6px` (`UDim.new(0, 6)`)
  * Thanh Stat Bar: `3px` (`UDim.new(0, 3)`)
* **Viền (`UIStroke`):**
  * Panel lớn: `Thickness = 1.5`, màu `Steel Border (64, 70, 80)`
  * Thẻ con / Nút có viền: `Thickness = 1`, màu `Steel Border (64, 70, 80)`
* **Khoảng cách chuẩn (Spacing):**
  * Lề ngoài sát cạnh màn hình: `32px`
  * Lề trong của panel (Padding): `18px – 28px`
  * Khoảng cách giữa các nút/dòng: `10px – 14px`

### Font chữ (Typography)
* **Tiêu đề lớn / Nút hành động chính:** `Enum.Font.GothamBlack` (`24px – 36px` cho tiêu đề, `16px – 18px` cho nút lớn).
* **Nhãn mục / Nút phụ / Tab:** `Enum.Font.GothamBold` (`12px – 14px`).
* **Tên người chơi / Thông số:** `Enum.Font.GothamMedium` (`13px – 14px`).
* **Mô tả dài:** `Enum.Font.Gotham` (`12px – 14px`, bật `TextWrapped = true`).

---

## 4. Quy Chuẩn Bố Cục Theo Màn Hình

1. **Màn hình Home (`HomeScreen.luau`):**
   * Sidebar cố định bên trái (`Width = 320px`, lề `32px`).
   * Toàn bộ phần giữa và bên phải để trống để hiển thị nhân vật 3D đứng trong bối cảnh thật.
2. **Kho Vũ Khí (`LoadoutScreen.luau`):**
   * Danh sách vũ khí chia tab (`VŨ KHÍ CHÍNH` / `VŨ KHÍ PHỤ`) nằm ở cột trái (`Width = 320px`).
   * Chính giữa để thoáng hoàn toàn cho Camera chiếu vào mô hình súng 3D đặt trên bàn sửa súng (thảm cao su tối màu, ánh đèn xưởng ấm).
   * Bảng thông số (4 thanh bar: Sát thương, Tốc độ bắn, Độ ổn định, Băng đạn) đặt gọn ở góc dưới bên phải (`360 x 250px`).
3. **Sảnh chờ & Cài đặt (`LobbyScreen.luau`, `SettingsScreen.luau`):**
   * Đặt ở trung tâm màn hình trên nền tối mờ nhẹ (`BackgroundTransparency = 0.2`) để giữ tập trung khi thao tác danh sách hoặc thông số.

---

## 5. Tài Liệu & File Tham Chiếu Trong Dự Án

* **Ảnh mẫu thiết kế:**
  * Kho vũ khí (chuẩn phong cách bàn sửa súng): [loadout_mockup.jpg](file:///c:/Users/ASUS/Desktop/Task%20c%C3%A1%20nh%C3%A2n/Roblox-BREAKCOVER/assets/UI/loadout_mockup.jpg)
  * Sảnh chờ: [lobby_mockup.jpg](file:///c:/Users/ASUS/Desktop/Task%20c%C3%A1%20nh%C3%A2n/Roblox-BREAKCOVER/assets/UI/lobby_mockup.jpg)
* **Code mẫu chuẩn (`--!strict`):**
  * [HomeScreen.luau](file:///c:/Users/ASUS/Desktop/Task%20c%C3%A1%20nh%C3%A2n/Roblox-BREAKCOVER/src/client/UI/Screens/HomeScreen.luau)
  * [LoadoutScreen.luau](file:///c:/Users/ASUS/Desktop/Task%20c%C3%A1%20nh%C3%A2n/Roblox-BREAKCOVER/src/client/UI/Screens/LoadoutScreen.luau)
  * [LobbyScreen.luau](file:///c:/Users/ASUS/Desktop/Task%20c%C3%A1%20nh%C3%A2n/Roblox-BREAKCOVER/src/client/UI/Screens/LobbyScreen.luau)
  * [SettingsScreen.luau](file:///c:/Users/ASUS/Desktop/Task%20c%C3%A1%20nh%C3%A2n/Roblox-BREAKCOVER/src/client/UI/Screens/SettingsScreen.luau)
