# Kiến trúc BREAKCOVER

## Nguyên tắc

Server là nguồn sự thật duy nhất cho HP, damage, ammo, cooldown, durability, trạng thái trận và kết quả. Client chỉ gửi ý định, hiển thị trạng thái đã xác nhận và có thể prediction phần nhìn thấy nếu luôn có reconciliation.

```mermaid
flowchart LR
    Input[Client Input] -->|ActionRequest| Gateway[RemoteHandler]
    Gateway --> Validator[RequestValidator]
    Validator --> Services[Server Domain Services]
    Services --> State[Authoritative State]
    State -->|StateSync / Events| Presentation[Client UI, Camera, Animation, VFX]
    Config[Shared Config + Types] --> Validator
    Config --> Services
    Config --> Presentation
```

## Biên module

- `src/shared/Config`: số liệu nghiệp vụ duy nhất, immutable và được validate khi bootstrap.
- `src/shared/Types`: type contract dùng chung; không chứa runtime state toàn cục.
- `src/shared/Network`: tên remote, payload schema và validation không phụ thuộc service.
- `src/shared/State`: transition rule thuần, không gây side effect.
- `src/shared/Service`: lifecycle orchestration.
- `src/server`: ownership trạng thái và luật gameplay.
- `src/client`: input và presentation; không được ghi trạng thái authoritative.

## Dependency rule

```mermaid
flowchart TD
    Client --> Shared
    Server --> Shared
    ServerDomain --> ServerInfrastructure
    ServerInfrastructure --> Shared
```

`Shared` không require `Client` hoặc `Server`. Service chỉ truy cập service khác qua dependency khai báo và context nhận trong `Init`. Không require chéo hai chiều; nếu hai domain cần chung schema/rule, chuyển phần đó vào `shared`.

## Lifecycle

Mỗi service runtime phải có `Name`, tùy chọn `Dependencies`, và:

1. `Init(context)`: lấy dependency, tạo state nội bộ; không bắt đầu loop/gameplay.
2. Khi tất cả `Init` thành công, runner gọi `Start()` theo thứ tự topo.
3. `Destroy()` chạy theo thứ tự ngược, disconnect connection, cancel task/timer và xóa reference.

Nếu `Init` hoặc `Start` lỗi, runner hủy toàn bộ service đã init. Circular/missing dependency làm bootstrap fail-fast. Scaffold hiện tại chưa được đăng ký vào runner cho đến khi từng service đáp ứng interface.

Thứ tự bootstrap Giai đoạn 1 hiện tại: Config validation → PlayerStateService → MatchService → RoundService → RequestValidator → RemoteHandler. Các service gameplay từ Giai đoạn 2 trở đi chỉ được thêm vào runner sau khi triển khai đủ lifecycle.

## Cleanup và thời gian

- Dùng server clock cho mọi deadline nghiệp vụ.
- Mọi callback async phải mang `roundId` hoặc cancellation token và kiểm tra trước khi mutate.
- Connection/task thuộc service nào phải được service đó cleanup.
- State của hiệp cũ không được giữ reference sang hiệp mới.

## Quyết định hoãn

- DI framework, Promise library, reactive UI framework: chưa cần.
- Snapshot delta/compression, client prediction mức nào, lag compensation: TBD sau đo thực tế Giai đoạn 1.
