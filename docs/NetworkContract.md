# Network Contract

## Quy tắc chung

Remote nằm trong `ReplicatedStorage/BREAKCOVERRemotes`. Protocol hiện là `1`. Payload client không bao giờ chứa damage, HP mới, ammo mới, cooldown mới, durability mới hoặc kết quả trận.

Request không hợp lệ bị bỏ, được log có giới hạn và không làm crash server. Vi phạm lặp lại có thể sinh telemetry; chính sách kick là **TBD**, chưa được tự động áp dụng.

## ActionRequest

- Direction: Client → Server.
- Sender/receiver: owning client → server network gateway.
- Rate limit hai lớp theo người chơi: global `40/30 request/s`, sau đó bucket theo nhóm: Fire `12/10`, Aim `10/8`, Movement `6/3`, WeaponUtility `6/3` (capacity/refill mỗi giây). Đây là giới hạn bảo vệ mạng, không thay thế fire-rate/cooldown validation của gameplay.
- Schema: `{ protocolVersion, roundId, sequence, action, clientTime, payload }`.
- Validation: đúng protocol; integer dương; sequence lớn hơn sequence đã nhận; đúng round; action hợp lệ; schema theo action; người chơi/phase/resource/cooldown hợp lệ.
- Error: drop request; không echo dữ liệu nhạy cảm; StateSync kế tiếp sửa prediction.

```lua
{
    protocolVersion = 1,
    roundId = 4,
    sequence = 21,
    action = "Fire",
    clientTime = 125.25,
    payload = { aimPoint = Vector3.new(10, 4, -30) },
}
```

Action P0: `AimStart`, `AimStop`, `Fire`, `Reload`, `EquipWeapon`, `Slide`, `LeaveCover`. `Fire` chỉ nhận `aimPoint: Vector3`; server lấy origin từ Attachment `WeaponMuzzle`/`Muzzle`. `clientTime` dùng server-synchronized clock và được chấp nhận trong phạm vi ±2 giây. Client không gửi origin, hit target hoặc damage.

## StateSync

- Direction: Server → Client.
- Sender/receiver: authoritative server → một hoặc hai client liên quan.
- Payload: `{ protocolVersion, serverTime, match, players, weapons }`.
- Validation client: đúng protocol/schema; snapshot mới hơn state đang hiển thị.
- StateSync hiện phát theo match transition và sau action làm thay đổi combat/ammo state; chưa polling định kỳ. Coalescing chi tiết sẽ được profiling trước khi tối ưu.
- Error: client bỏ snapshot sai schema và giữ snapshot hợp lệ gần nhất.

```lua
{ protocolVersion = 1, serverTime = 130.0, match = {}, players = {}, weapons = {} }
```

## RoundEvent

- Direction: Server → Client.
- Sender/receiver: Match/Round service → cả hai client.
- Payload: `{ roundId, event, serverTime, data }`; event là `Countdown`, `Started`, `CaptureOpened`, `Ended`, `MatchEnded`.
- Validation: round không cũ; event hợp lệ; result chỉ do server tạo.
- Rate limit: theo transition, không gửi polling.
- Error: event cũ bị bỏ; state cuối cùng được phục hồi qua StateSync.

```lua
{ roundId = 4, event = "Ended", serverTime = 210, data = { reason = "Capture", winnerUserId = 123 } }
```

## CoverUpdated

- Direction: Server → Client.
- Sender/receiver: Cover service → client liên quan hoặc cả trận.
- Payload: `{ coverId, durability, maximumDurability, isDestroyed, serverTime }`.
- Validation: ID đã đăng ký; `0 <= durability <= maximumDurability`; destroyed tương thích durability 0.
- Rate limit: coalesce theo cover tối đa một update/frame; luôn gửi transition destroyed.
- Error: client không tự suy ra damage; chờ StateSync/resync nếu payload sai.

```lua
{ coverId = "Cover_A_03", durability = 580, maximumDurability = 600, isDestroyed = false, serverTime = 142.1 }
```

## ActionFeedback

- Direction: Server → owning client.
- Mục đích: phản hồi action bị từ chối và hit marker đã được server xác nhận.
- Payload tối thiểu: `{ kind = "Rejected", action, reason }` hoặc `{ kind = "Hit", targetType }`.
- Client chỉ dùng để trình bày; payload này không thay đổi authoritative state.

## Validation pipeline

Transport schema → protocol → rate limit → player/session → round/sequence → state transition → resource/cooldown → domain execution. Chỉ bước cuối được mutate authoritative state.
