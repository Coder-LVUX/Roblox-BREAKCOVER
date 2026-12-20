# Máy trạng thái

Runtime rule dùng chung nằm tại `src/shared/State/StateTransitionRules.luau`. Transition không được liệt kê là không hợp lệ. Self-transition được phép như no-op, không tự phát event.

## Match

```mermaid
stateDiagram-v2
    Waiting --> Countdown: đủ 2 người
    Countdown --> Waiting: người rời trước hiệp 1
    Countdown --> RoundActive: hết 3 giây
    RoundActive --> RoundResult: elimination/capture/timeout/forfeit
    RoundResult --> Countdown: còn hiệp
    RoundResult --> MatchResult: đủ điều kiện kết thúc
    MatchResult --> Destroyed
```

## Player movement và cover

Player: `Free`, `Covered`, `Peeking`, `Sliding`, `Locked`, `Dead`. Cover posture chi tiết: `Free → Attaching → Covered → Peeking → Lowering → Covered`; có thể `Detaching → Free` từ trạng thái gắn cover hợp lệ. Cover vỡ buộc detach; biểu diễn transition cưỡng bức chi tiết là **TBD** khi triển khai service.

Không hợp lệ: bắn khi `Covered` kín, đổi hướng/bắn/reload khi `Sliding`, rời `Dead`, slide khi `Locked` hoặc reload.

## Weapon

`Ready → Reloading → Ready`; đổi súng hủy reload và trở về ready của vũ khí đích. Match/slide có thể khóa weapon bằng `Locked`. Trạng thái empty là dữ liệu magazine, không phải state riêng.

## Slide

`Ready → Sliding → Recovering → Ready`. Có thể slide từ `Recovering` nếu còn charge và đủ 1 giây; timer charge hiện hữu không reset. `Locked` dùng khi phase/player không cho thao tác.

## Xung đột hành động

Server xử lý action tuần tự theo sequence đã chấp nhận trong một player. Khi kết thúc cùng tick: damage → capture → timeout/HP. Slide bắt đầu hủy aim/cover. Reload đang chạy chặn slide; đổi súng hủy reload. Việc hai request khác loại có cùng client timestamp được phân xử theo thứ tự server nhận sau sequence; batching và tick model chính xác là **TBD**.
