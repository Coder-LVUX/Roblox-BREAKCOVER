# Đặc tả bản đồ P0

## Bố cục

Bản đồ là nhà kho đối xứng. Theo hướng từ đầu A: spawn A → tuyến phòng thủ A → tuyến tấn công A → trung tâm → tuyến tấn công B → tuyến phòng thủ B → spawn B.

| Tuyến | Trái | Giữa | Phải |
|---|---|---|---|
| Phòng thủ A | Sandbag | Concrete | WoodCrate |
| Tấn công A | MetalCrate | Lối trống | Sandbag |
| Trung tâm | Điểm P1 | Capture zone | Điểm P1 |
| Tấn công B | Sandbag | Lối trống | MetalCrate |
| Phòng thủ B | WoodCrate | Concrete | Sandbag |

Điểm tiếp tế là P1, không kích hoạt trong bản P0.

## Điều kiện nghiệm thu hình học

- Spawn A/B không có line-of-sight trực tiếp.
- Mỗi spawn có ít nhất hai tuyến độc lập đến trung tâm khi cover còn nguyên.
- Mỗi tuyến phòng thủ có ít nhất một chuyển tuyến 12–15 stud với đường trượt không bị cản.
- Tường cố định chỉ làm biên; mọi cover trong vùng giao tranh thuộc một trong sáu loại phá được.
- Capture zone là hình tròn bán kính 8 stud, dễ nhận biết từ hai tuyến tấn công.
- Kiểm tra vị trí capture theo tâm nhân vật trên mặt phẳng ngang, tính cả đường biên.

## Quy ước instance

Dùng `CollectionService` tags, không dựa vào tên hierarchy để xử lý gameplay:

- `BC_Spawn`: Attribute `Side` = `A|B`.
- `BC_Cover`: `CoverId` duy nhất, `CoverType` thuộc config.
- `BC_CoverPoint`: `CoverId`, `CoverPointId`, hướng bám mặt chắn.
- `BC_CaptureZone`: đúng một instance P0.

Map registry phải fail validation nếu ID trùng, type không tồn tại, thiếu spawn/capture hoặc cover point tham chiếu cover không tồn tại. Kích thước chính xác nhà kho, trần và giới hạn vertical raycast là **TBD**.

## Development arena

Khi chạy trong Roblox Studio mà place chưa có đủ `BC_Spawn` và `BC_CaptureZone`, `MapService` tạo một arena kỹ thuật tối thiểu gồm floor, hai spawn và capture marker. Arena này chỉ phục vụ test Giai đoạn 0–3, không chứa cover và không được tạo trong production. Warehouse chính thức vẫn phải tuân thủ toàn bộ đặc tả phía trên.
